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
    "hypr/scripts/wallpaper.sh" = {
      source = ./hypr/scripts/wallpaper.sh;
      executable = true;
    };
  };
}
