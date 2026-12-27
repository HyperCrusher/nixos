{ pkgs, ... }:

{
  imports = [
    ../../home/core
    ../../home/desktop
    ./desktop-entries
  ];

  home.packages = with pkgs; [
    (discord.overrideAttrs (old: {
      extraBwrapArgs = (old.extraBwrapArgs or [ ]) ++ [ "--symlink /.host-etc/brave /etc/brave" ];
    }))
    ani-cli
    android-tools
    android-file-transfer
    fluxer-bin
    vintagestory
    prismlauncher
    pkgsRocm.blender
    seahorse
    qbittorrent
  ];

  dconf.settings."org/virt-manager/virt-manager/connections" = {
    autoconnect = [ "qemu:///system" ];
    uris = [ "qemu:///system" ];
  };

  home.stateVersion = "25.11";
}
