{ ... }:

let
  palette = import ../../palette.nix;
in
{
  services.mako = {
    enable = true;
    settings = {
      font = "JetBrainsMono Nerd Font 11";
      background-color = "#${palette.bgLight}";
      text-color = "#${palette.fgDark}";
      border-color = "#${palette.blue}";
      border-size = 2;
      border-radius = 8;
      padding = "12";
      margin = "12";
      width = 360;
      default-timeout = 15000;
      ignore-timeout = true;
      "urgency=low".border-color = "#${palette.grayDark}";
      "urgency=critical" = {
        border-color = "#${palette.red}";
        default-timeout = 0;
      };
      "app-name=\"NetworkManager Applet\"".invisible = 1;
    };
  };
}
