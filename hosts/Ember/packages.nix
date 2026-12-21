{ pkgs, inputs, ... }:

{
  environment.systemPackages = with pkgs; [
    gnupg
    proton-vpn
    whois
    inputs.claude-desktop.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop-with-fhs
  ];

  programs.gnupg.agent.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
