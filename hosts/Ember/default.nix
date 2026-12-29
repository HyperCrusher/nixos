{ ... }:

{
  imports = [
    ../../modules/core
    ../../modules/desktop

    ./hardware-configuration.nix
    ./boot.nix
    ./graphics-card.nix
    ./network.nix
    ./bluetooth.nix
    ./users.nix
    ./packages.nix
    ./direnv.nix
    ./claude-desktop.nix
    ./wps.nix
    ./gaming.nix
    ./jellyfin.nix
    ./ollama.nix
    ./virtualisation.nix
  ];

  system.stateVersion = "25.11";
}
