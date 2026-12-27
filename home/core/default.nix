{ ... }:

{
  imports = [
    ./zsh
    ./git.nix
    ./ssh.nix
    ./sops.nix
  ];

  programs.home-manager.enable = true;
}
