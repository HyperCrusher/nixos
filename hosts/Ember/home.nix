{ pkgs, ... }:

{
  imports = [
    ../../home/core
    ../../home/desktop
    ./desktop-entries
  ];

  home.packages = with pkgs; [
    (discord.overrideAttrs (old: {
      # the sandbox hides /etc/brave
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

  home.stateVersion = "25.11";
}
