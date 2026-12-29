{ ... }:

{
  imports = [
    ../home-manager.nix
    ./nix.nix
    ./settings.nix
    ./console.nix
    ./tailscale.nix
    ./zsh.nix
    ./neovim.nix
    ./packages.nix
  ];
}
