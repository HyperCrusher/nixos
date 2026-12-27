#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
hosts_dir="$repo_dir/hosts"

die() {
  echo "$*" >&2
  exit 1
}

[[ $EUID -eq 0 ]] || die "This needs root. Try: sudo $0"
mountpoint -q /mnt || die "Nothing is mounted at /mnt. Partition and mount your disks first."

if ! command -v git >/dev/null 2>&1 || ! command -v fzf >/dev/null 2>&1; then
  exec nix-shell -p git fzf --run "$(printf '%q ' "$0" "$@")"
fi

if [[ "$repo_dir" != /mnt/* ]]; then
  echo "Heads up: this repo is in $repo_dir, not under /mnt, so it won't be on the installed system." >&2
fi

mapfile -t machines < <(find "$hosts_dir" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort)
[[ ${#machines[@]} -gt 0 ]] || die "There are no machine folders in $hosts_dir."

machine="${1:-}"
if [[ -z "$machine" ]]; then
  machine="$(printf '%s\n' "${machines[@]}" | fzf --prompt="Machine > " --height=40% --reverse)" \
    || die "No machine picked, so nothing was installed."
fi
[[ -d "$hosts_dir/$machine" ]] || die "There's no machine called '$machine'. Available: ${machines[*]}"

echo "Writing the hardware config for $machine"
nixos-generate-config --root /mnt --show-hardware-config > "$hosts_dir/$machine/hardware-configuration.nix"
git -C "$repo_dir" add "hosts/$machine/hardware-configuration.nix"

export NIX_CONFIG="extra-experimental-features = nix-command flakes"
has_secrets="$(nix eval "$repo_dir#nixosConfigurations.$machine.options" --apply 'options: options ? sops')"

if [[ "$has_secrets" == true ]]; then
  if [[ ! -f /root/.ssh/id_ed25519_sk_rk_github ]]; then
    echo "Plug in the YubiKey. It needs your FIDO PIN once, then a touch, to unlock the secrets repo."
    mkdir -p /root/.ssh && chmod 700 /root/.ssh
    (cd /root/.ssh && ssh-keygen -K -N "") || die "Could not read the bootstrap key from the YubiKey."
  fi
  cat > /root/.ssh/config <<EOF
Host github.com
  IdentityFile /root/.ssh/id_ed25519_sk_rk_github
  IdentitiesOnly yes
  StrictHostKeyChecking accept-new
EOF

  echo "Getting the newest secrets, touch the YubiKey whenever it blinks"
  nix flake update nix-secrets --flake "$repo_dir"
  [[ -d /mnt/home/nix-secrets ]] || git clone -q git@github.com:HyperCrusher/nix-secrets.git /mnt/home/nix-secrets
  secrets="$(nix eval --raw --impure --expr "(builtins.getFlake \"$repo_dir\").inputs.nix-secrets.outPath")/secrets"
  tools=(nix shell --inputs-from "$repo_dir" nixpkgs#sops nixpkgs#age-plugin-yubikey nixpkgs#pcsclite --command)

  key_file=/mnt/var/lib/sops-nix/key.txt
  if [[ ! -f "$key_file" ]]; then
    [[ -f "$secrets/$machine.key" ]] || die "The secrets repo has no secrets/$machine.key. Follow the Secrets section in the README first."

    # the ISO doesn't run pcscd
    if [[ ! -S /run/pcscd/pcscd.comm ]]; then
      ccid="$(nix build --no-link --print-out-paths --inputs-from "$repo_dir" nixpkgs#ccid)"
      PCSCLITE_HP_DROPDIR="$ccid/pcsc/drivers" "${tools[@]}" pcscd --disable-polkit
    fi

    mkdir -p "$(dirname "$key_file")"
    for _ in 1 2 3 4 5; do
      echo "Touch the YubiKey to unlock the key for $machine"
      SOPS_AGE_KEY_FILE="$secrets/../yubikey-identity.txt" "${tools[@]}" sops decrypt --output "$key_file" "$secrets/$machine.key" \
        && chmod 600 "$key_file" && break
    done
    [[ -f "$key_file" ]] || die "Could not unlock the key for $machine with the YubiKey."
  fi
  SOPS_AGE_KEY_FILE="$key_file" "${tools[@]}" sops decrypt "$secrets/shared.yaml" >/dev/null \
    || die "The key for $machine can't open secrets/shared.yaml. Add it to .sops.yaml, run sops updatekeys secrets/shared.yaml and push."
fi

echo "Installing $machine, this takes a while"
attempt=1
until nixos-install --no-root-passwd --flake "$repo_dir#$machine" \
  --option extra-substituters "https://nix-community.cachix.org https://cache.numtide.com" \
  --option extra-trusted-public-keys "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs= niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=" \
  --option http-connections 4 \
  --option max-substitution-jobs 2 \
  --option download-attempts 10 \
  --option connect-timeout 30; do
  [[ $attempt -lt 3 ]] || die "The install failed $attempt times in a row. Scroll up for the last error."
  attempt=$((attempt + 1))
  echo "That failed. Waiting a bit, then picking up where it left off (try $attempt of 3)" >&2
  sleep 15
done

mapfile -t users < <(awk -F: '$3 >= 1000 && $3 < 30000 { print $1 }' /mnt/etc/passwd | sort)
[[ ${#users[@]} -gt 0 ]] || die "Install is done, but $machine has no normal user, so the repo is still in $repo_dir."

user="${users[0]}"
if [[ ${#users[@]} -gt 1 ]]; then
  user="$(printf '%s\n' "${users[@]}" | fzf --prompt="Who owns the repo? > " --height=40% --reverse)" \
    || die "No user picked. Install is done, repo is still in $repo_dir."
fi
user_home="$(awk -F: -v u="$user" '$1 == u { print $6 }' /mnt/etc/passwd)"
dest="/mnt$user_home/Repos/nixos"

echo "Moving the repo to $user's home"
mkdir -p "$(dirname "$dest")"
if [[ "$repo_dir" == /mnt/* ]]; then
  mv "$repo_dir" "$dest"
else
  cp -a "$repo_dir" "$dest"
fi
if [[ "$has_secrets" == true ]]; then
  git -C "$dest" remote set-url origin git@github.com:HyperCrusher/nixos.git
  [[ -d "/mnt$user_home/Repos/nix-secrets" ]] || mv /mnt/home/nix-secrets "/mnt$user_home/Repos/nix-secrets"
fi
nixos-enter --root /mnt -c "chown -R $user: $user_home/Repos"

cat <<EOF

Done. Reboot, log in as $user, then:
  sudo tailscale up --ssh

On a server, run join-network instead.
EOF
