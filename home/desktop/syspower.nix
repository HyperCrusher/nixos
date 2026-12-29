{ pkgs, ... }:

let
  logoutScript = pkgs.writeShellScriptBin "logout-wrapper" ''
    exec ${pkgs.systemd}/bin/loginctl terminate-session "$XDG_SESSION_ID"
  '';
in
{
  xdg.desktopEntries = {
    reboot = {
      name = "Reboot";
      exec = "${pkgs.systemd}/bin/systemctl reboot";
      icon = "system-reboot";
      categories = [ "System" ];
    };

    shutdown = {
      name = "Shutdown";
      exec = "${pkgs.systemd}/bin/systemctl poweroff";
      icon = "system-shutdown";
      categories = [ "System" ];
    };

    logout = {
      name = "Logout";
      exec = "${logoutScript}/bin/logout-wrapper";
      icon = "system-log-out";
      categories = [ "System" ];
    };
  };
}
