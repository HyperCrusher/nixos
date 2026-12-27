{ pkgs, ... }:

{
  environment.systemPackages = [
    # the build fails on its missing python metadata
    (pkgs.proton-vpn.overrideAttrs { dontCheckPythonMetadata = true; })
  ];
}
