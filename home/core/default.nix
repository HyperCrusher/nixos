{ ... }:

{
  imports = [
    ./zsh
    ./sops.nix
    ../editors
  ];

  programs.home-manager.enable = true;
}
