{ pkgs, inputs, ... }:

let
  claude-desktop =
    inputs.claude-desktop.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop.override
      {
        nodePackages.asar = pkgs.asar;
      };
in
{
  environment.systemPackages = with pkgs; [
    gnupg
    proton-vpn
    whois
    claude-desktop
    nodejs
    uv
  ];

  programs.gnupg.agent.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    settings.whitelist.prefix = [ "/home/Hyper/Repos" ];
  };
}
