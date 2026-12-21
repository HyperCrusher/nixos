{ ... }:

let
  username = "Hyper";
in
{
  users.users.${username} = {
    isNormalUser = true;
    initialPassword = "changeme";
    extraGroups = [
      "wheel"
      "networkmanager"
      "libvirtd"
      "docker"
      "gamemode"
    ];
  };

  services.displayManager.autoLogin = {
    enable = true;
    user = username;
  };

  home-manager.users.${username} = import ./home.nix;
}
