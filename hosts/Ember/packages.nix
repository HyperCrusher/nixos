{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    gnupg
    whois
  ];

  programs.gnupg.agent.enable = true;
}
