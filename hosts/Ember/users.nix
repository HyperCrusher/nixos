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

  home-manager.users.${username} = import ./home.nix;
}
