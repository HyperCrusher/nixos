{ ... }:

{
  imports = [
    ../home-manager.nix
    ./nix.nix
    ./settings.nix
    ./console.nix
    ./tailscale.nix
    ./yubikey.nix
    ./sops.nix
    ./packages.nix
  ];
}
