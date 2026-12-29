{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    gnupg
    whois
    jan
    opencode
  ];

  programs.gnupg.agent.enable = true;
}
