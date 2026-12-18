{ pkgs, inputs, ... }:

let
  hyprsplit = inputs.hyprsplit.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  home.file."Pictures/wallpapers".source = inputs.wallpapers;

  xdg.configFile = {
    "hypr/hyprsplit/init.lua".source = "${hyprsplit.hyprsplitlua}/share/hyprsplit/init.lua";
    "hypr/hyprland.lua".source = ./hypr/hyprland.lua;
    "hypr/autostart.lua".source = ./hypr/autostart.lua;
    "hypr/general.lua".source = ./hypr/general.lua;
    "hypr/keybinds.lua".source = ./hypr/keybinds.lua;
    "hypr/monitors.lua".source = ./hypr/monitors.lua;
    "hypr/rules.lua".source = ./hypr/rules.lua;
    "hypr/hyprpaper.conf".source = ./hypr/hyprpaper.conf;
    "hypr/startup.mp3".source = pkgs.fetchurl {
      url = "https://cdn.pixabay.com/download/audio/2025/05/31/audio_ab68e9bc04.mp3?filename=universfield-new-notification-08-352461.mp3";
      hash = "sha256-htln8sRsRYw357Xsi9sHNMpjD1uaXfeHDHFuWsEbECs=";
    };
    "hypr/scripts/wallpaper.sh" = {
      source = ./hypr/scripts/wallpaper.sh;
      executable = true;
    };
  };
}
