{ ... }:

{
  imports = [
    ../home-manager.nix
    ./nix.nix
    ./settings.nix
    ./console.nix
    ./ssh.nix
    ./packages.nix
  ];
}
