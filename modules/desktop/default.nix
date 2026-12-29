{ ... }:

{
  imports = [
    ./yubikey.nix
    ./sops.nix
    ./tailscale.nix
    ./sddm.nix
    ./keyring.nix
    ./hyprland.nix
    ./plymouth.nix
    ./grub.nix
    ./audio.nix
    ./power.nix
    ./fonts.nix
    ./input-method.nix
    ./theme.nix
    ./emacs.nix
    ./ghostty.nix
    ./rofi.nix
    ./thunar.nix
    ./brave.nix
    ./protonvpn.nix
    ./packages.nix
  ];
}
