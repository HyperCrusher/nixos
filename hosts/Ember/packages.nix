{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    gnupg
    proton-vpn
    whois
  ];

  programs.gnupg.agent.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
