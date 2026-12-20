{ ... }:

{
  imports = [
    ../../modules/core
    ../../modules/desktop

    ./hardware-configuration.nix
    ./boot.nix
    ./graphicscard.nix
    ./network.nix
    ./users.nix
    ./packages.nix
    ./office.nix
    ./gaming.nix
    ./jellyfin.nix
    ./virtualisation.nix
  ];

  system.stateVersion = "25.11";
}
