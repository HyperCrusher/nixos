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

echo "Installing $machine, this takes a while"
attempt=1
until nixos-install --flake "$repo_dir#$machine" \
  --option extra-substituters "https://nix-community.cachix.org" \
  --option extra-trusted-public-keys "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=" \
  --option http-connections 4 \
  --option max-substitution-jobs 2 \
  --option download-attempts 10 \
  --option connect-timeout 30; do
  [[ $attempt -lt 3 ]] || die "The install failed $attempt times in a row. Scroll up for the last error."
  attempt=$((attempt + 1))
  echo "That failed. Waiting a bit, then picking up where it left off (try $attempt of 3)" >&2
  sleep 15
done

cat <<EOF

$machine is installed. Reboot, log in, then run:
  mkdir -p ~/Repos
  sudo mv /etc/nixos ~/Repos/nixos
  sudo chown -R \$USER: ~/Repos/nixos
  passwd
  sudo tailscale up --ssh
EOF
