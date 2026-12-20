{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    krita
    mpv
    pavucontrol
    rofi
    ghostty
    brave
    waypipe
    ntfs3g
    mako
    hyprpaper
    hyprshot
    yazi
    wl-clipboard
  ];

  programs.nm-applet.enable = true;
  programs.udevil.enable = true;
  services.devmon.enable = true;
}
