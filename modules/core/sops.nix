{
  inputs,
  lib,
  machine,
  ...
}:

let
  file = inputs.nix-secrets + "/secrets/${machine}.yaml";
in
{
  imports = [ inputs.sops-nix.nixosModules.sops ];

  sops = lib.mkIf (builtins.pathExists file) {
    defaultSopsFile = file;
    age.keyFile = "/var/lib/sops-nix/key.txt";
    secrets.example = { };
  };
}
