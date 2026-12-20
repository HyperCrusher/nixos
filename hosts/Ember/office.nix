{
  lib,
  pkgs,
  inputs,
  ...
}:

{
  programs.firejail = {
    enable = true;
    wrappedBinaries =
      lib.genAttrs
        [
          "wps"
          "et"
          "wpp"
          "wpspdf"
        ]
        (name: {
          executable = "${pkgs.wpsoffice}/bin/${name}";
          extraArgs = [ "--net=none" ];
        });
  };

  fonts.packages = [
    inputs.wpsFonts.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
