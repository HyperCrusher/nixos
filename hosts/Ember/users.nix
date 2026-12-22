{ config, ... }:

let
  username = "Hyper";
in
{
  users.mutableUsers = false;

  users.users.${username} = {
    isNormalUser = true;
    hashedPasswordFile = config.sops.secrets.hyper_password_hash.path;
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
