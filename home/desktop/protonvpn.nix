{ lib, pkgs, ... }:

let
  appConfig = pkgs.writeText "proton-vpn-app-config.json" (
    builtins.toJSON {
      tray_pinned_servers = [ ];
      connect_at_app_startup = "FASTEST";
      start_app_minimized = true;
    }
  );
in
{
  home.activation.seedProtonVpnConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    config="$HOME/.config/Proton/VPN/app-config.json"
    if [ ! -f "$config" ] && [ ! -v DRY_RUN ]; then
      mkdir -p "$(dirname "$config")"
      cp ${appConfig} "$config"
      chmod 600 "$config"
    fi
  '';
}
