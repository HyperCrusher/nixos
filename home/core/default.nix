{ ... }:

{
  imports = [
    ./zsh
    ./sops.nix
  ];

  programs.home-manager.enable = true;
}
