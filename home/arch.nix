{ ... }:

{
  imports = [
    ./core
    ./desktop
  ];

  targets.genericLinux.enable = true;

  home.username = "Hyper";
  home.homeDirectory = "/home/Hyper";
  home.stateVersion = "25.11";
}
