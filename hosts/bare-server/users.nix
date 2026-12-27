{ ... }:

let
  username = "Hyper";
in
{
  users.users.${username} = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
  };

  home-manager.users.${username} = import ./home.nix;
}
