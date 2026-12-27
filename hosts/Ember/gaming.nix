{ pkgs, ... }:

{
  programs.steam = {
    package = pkgs.steam.override {
      # the sandbox hides /etc/brave
      extraBwrapArgs = [ "--symlink /.host-etc/brave /etc/brave" ];
    };
    enable = true;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
    protontricks.enable = true;
  };

  programs.gamescope.enable = true;

  environment.systemPackages = [ pkgs.mangohud ];

  programs.gamemode = {
    enable = true;
    enableRenice = true;
    settings.general.renice = 10;
  };
}
