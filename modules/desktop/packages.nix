{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    krita
    mpv
    pavucontrol
    rofi
    ghostty
    waypipe
    ntfs3g
    hyprpaper
    libnotify
    hyprshot
    yazi
    wl-clipboard
  ];

  programs.nm-applet.enable = true;
  programs.udevil.enable = true;
  services.devmon.enable = true;
}
