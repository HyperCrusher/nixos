machine="${1:-}"
address="${2:-$machine}"
repo="$HOME/Repos/nixos"
hardware="$repo/hosts/$machine/hardware-configuration.nix"

if [[ -z "$machine" || ! -d "$repo/hosts/$machine" ]]; then
  echo "Usage: deploy <machine> [address], with a machine from $repo/hosts" >&2
  exit 1
fi

if ! name="$(ssh "$address" hostname)"; then
  echo "Can't reach $address over SSH. Has it run join-network?" >&2
  exit 1
fi
if [[ "$name" != "$machine" && "$name" != bare-server ]]; then
  echo "$address is $name, not $machine. Only a bare-server can become another machine." >&2
  exit 1
fi

git -C "$repo" add -N "hosts/$machine"
disks="$(nix eval --raw "$repo#nixosConfigurations.$machine.config.fileSystems" --apply \
  'fs: toString (builtins.filter (disk: builtins.match "/dev/.*" disk != null) (map (f: toString f.device) (builtins.attrValues fs)))')"

# shellcheck disable=SC2029
if ! ssh "$address" "ls $disks" >/dev/null 2>&1; then
  echo "The disks in hosts/$machine aren't the ones in $address, getting its hardware config"
  config="$(ssh "$address" sudo nixos-generate-config --show-hardware-config | nixfmt -)"
  echo "$config" > "$hardware"
fi

nixos-rebuild switch --flake "$repo#$machine" --target-host "$address" --sudo

if [[ "$name" != "$machine" ]]; then
  echo "Rebooting it, so it goes by its new name. Next time it's just: deploy $machine"
  ssh "$address" sudo reboot || true
fi
