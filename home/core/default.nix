{ ... }:

{
  imports = [
    ./zsh
    ./tmux.nix
  ];

  programs.home-manager.enable = true;
}
