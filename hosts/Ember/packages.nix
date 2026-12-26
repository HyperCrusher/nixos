{ pkgs, inputs, ... }:

let
  claude-desktop =
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop.override
      {
        commandLineArgs = "--password-store=gnome-libsecret";
      };
in
{
  environment.systemPackages = with pkgs; [
    gnupg
    (proton-vpn.overrideAttrs { dontCheckPythonMetadata = true; })
    whois
    claude-desktop
  ];

  programs.gnupg.agent.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    settings.whitelist.prefix = [ "/home/Hyper/Repos" ];
  };
}
