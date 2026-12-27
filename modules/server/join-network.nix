{ pkgs, ... }:

let
  joined = "/var/lib/tailscale-joined";

  joinNetwork = pkgs.writeShellScriptBin "join-network" ''
    set -euo pipefail

    sudo tailscale up --advertise-tags=tag:server
    name="$(tailscale status --json | jq -r '.Self.DNSName | split(".")[0]')"

    echo "Joined as $name. Try this on your own computer, in a second terminal:"
    echo "  ssh $USER@$name"
    read -rp "Did it work? SSH then closes for everything but Tailscale. [y/N] " answer
    if [[ "$answer" != [yY]* ]]; then
      echo "SSH is still open. Run join-network again once it works."
      exit 1
    fi

    sudo touch ${joined}
    sudo systemctl reload firewall
    echo "SSH now only works through Tailscale."
  '';
in
{
  environment.systemPackages = [ joinNetwork ];

  networking.firewall.extraCommands = ''
    [[ -e ${joined} ]] || ip46tables -A nixos-fw -p tcp --dport 22 -j nixos-fw-accept
  '';
}
