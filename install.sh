#!/usr/bin/env bash
  exec nix-shell -p git fzf age --run#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
hosts_dir="$repo_dir/hosts"

die() {
  echo "$*" >&2
  exit 1
}

[[ $EUID -eq 0 ]] || die "This needs root. Try: sudo $0"
mountpoint -q /mnt || die "Nothing is mounted at /mnt. Partition and mount your disks first."

if ! command -v git >/dev/null 2>&1 || ! command -v fzf >/dev/null 2>&1 || ! command -v age-keygen >/dev/null 2>&1; then
  exec nix-shell -p git fzf age --run "$(printf '%q ' "$0" "$@")"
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

key_file=/mnt/var/lib/sops-nix/key.txt
if [[ ! -f "$key_file" ]]; then
  echo "Making a secrets key for $machine"
  mkdir -p "$(dirname "$key_file")"
  age-keygen -pq=false -o "$key_file" 2>/dev/null
fi
host_age_key="$(age-keygen -y "$key_file")"

cat <<EOF

This machine's secrets key is:
  $host_age_key

If secrets/$machine.yaml exists in nix-secrets it must list this key, or the
install will fail to decrypt it. Add the key to .sops.yaml there, run
sops updatekeys secrets/$machine.yaml, and push, then continue.
EOF
read -rp "Press Enter to install "

echo "Installing $machine, this takes a while"
attempt=1
until nixos-install --flake "$repo_dir#$machine" \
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

mapfile -t users < <(awk -F: '$3 >= 1000 && $3 < 60000 { print $1 }' /mnt/etc/passwd | sort)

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
git -C "$dest" remote set-url origin git@github.com:HyperCrusher/nixos.git
[[ -d "/mnt$user_home/Repos/nix-secrets" ]] || git clone -q git@github.com:HyperCrusher/nix-secrets.git "/mnt$user_home/Repos/nix-secrets"
nixos-enter --root /mnt -c "chown -R $user: $user_home/Repos"

cat <<EOF

Done. Reboot, log in as $user, then:
  passwd
  sudo tailscale up --ssh

Secrets key again, for later: $host_age_key
EOF
