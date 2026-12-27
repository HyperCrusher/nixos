{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    krita
    mpv
    pavucontrol
    waypipe
    ntfs3g
    libnotify
    hyprshot
    yazi
    wl-clipboard
  ];

  programs.nm-applet.enable = true;
  programs.udevil.enable = true;
  services.devmon.enable = true;
}
