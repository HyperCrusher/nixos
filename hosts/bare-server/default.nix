{ ... }:

{
  imports = [
    ../../modules/core
    ../../modules/server

    ./hardware-configuration.nix
    ./boot.nix
    ./users.nix
  ];

  system.stateVersion = "27.05";
}
