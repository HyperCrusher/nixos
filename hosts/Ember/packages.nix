{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    whois
    jan
    opencode
  ];

  programs.gnupg.agent.enable = true;
}
