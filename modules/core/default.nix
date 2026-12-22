{ ... }:

{
  imports = [
    ../home-manager.nix
    ./nix.nix
    ./settings.nix
    ./console.nix
    ./ssh.nix
    ./yubikey.nix
    ./sops.nix
    ./packages.nix
  ];
}
