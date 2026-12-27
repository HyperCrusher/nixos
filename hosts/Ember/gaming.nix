{ pkgs, ... }:

{
  programs.steam = {
    enable = true;
    package = pkgs.steam.override {
      # the sandbox hides /etc/brave
      extraBwrapArgs = [ "--symlink /.host-etc/brave /etc/brave" ];
    };
    extraCompatPackages = [ pkgs.proton-ge-bin ];
    protontricks.enable = true;
  };

  programs.gamescope.enable = true;

  environment.systemPackages = with pkgs; [
    mangohud
    gale
  ];

  programs.gamemode = {
    enable = true;
    enableRenice = true;
    settings.general.renice = 10;
  };
}
