{ pkgs, lib, ... }:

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

  home.activation.blankDefaultKeyring = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    keyrings="$HOME/.local/share/keyrings"
    if [ ! -d "$keyrings" ] && [ ! -v DRY_RUN ]; then
      mkdir -p "$keyrings"
      chmod 700 "$keyrings"
      printf '%s\n' '[keyring]' 'display-name=Default keyring' \
        'ctime=0' 'mtime=0' 'lock-on-idle=false' 'lock-after=false' \
        > "$keyrings/Default_keyring.keyring"
      printf '%s\n' 'Default_keyring' > "$keyrings/default"
      chmod 600 "$keyrings"/*
    fi
  '';

  dconf.settings."org/virt-manager/virt-manager/connections" = {
    autoconnect = [ "qemu:///system" ];
    uris = [ "qemu:///system" ];
  };

  home.stateVersion = "25.11";
}
