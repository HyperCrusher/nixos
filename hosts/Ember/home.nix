{ pkgs, ... }:

{
  imports = [
    ../../home/core
    ../../home/desktop
    ./desktop-entries
  ];

  home.packages = with pkgs; [
    discord
    ani-cli
    android-tools
    android-file-transfer
    fluxer-bin
    vintagestory
    prismlauncher
    pkgsRocm.blender
  ];

  dconf.settings."org/virt-manager/virt-manager/connections" = {
    autoconnect = [ "qemu:///system" ];
    uris = [ "qemu:///system" ];
  };

  home.stateVersion = "25.11";
}
