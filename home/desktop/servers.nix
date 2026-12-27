{ pkgs, ... }:

let
  deploy = pkgs.writeShellApplication {
    name = "deploy";
    runtimeInputs = [
      pkgs.nixfmt
      pkgs.nixos-rebuild-ng
    ];
    text = builtins.readFile ./servers/deploy.sh;
  };
in
{
  home.packages = [ deploy ];
}
