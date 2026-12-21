{
  inputs,
  lib,
  machine,
  ...
}:

let
  hostFile = inputs.nix-secrets + "/secrets/${machine}.yaml";
in
{
  imports = [ inputs.sops-nix.nixosModules.sops ];

  sops = {
    age.keyFile = "/var/lib/sops-nix/key.txt";
    defaultSopsFile = inputs.nix-secrets + "/secrets/shared.yaml";
    secrets.hyper_password_hash.neededForUsers = true;
    secrets.example = lib.mkIf (builtins.pathExists hostFile) { sopsFile = hostFile; };
  };
}
