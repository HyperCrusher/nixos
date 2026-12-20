{ ... }:

{
  imports = [
    ./core
    ./desktop
  ];

  targets.genericLinux.enable = true;

  home = {
    username = "Hyper";
    homeDirectory = "/home/Hyper";
    stateVersion = "25.11";
  };
}
