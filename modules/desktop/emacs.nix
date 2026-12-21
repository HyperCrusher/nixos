{ pkgs, inputs, ... }:

{
  nixpkgs.overlays = [ inputs.emacs-overlay.overlays.default ];

  environment.systemPackages = [
    (pkgs.emacsWithPackagesFromUsePackage {
      package = inputs.emacs-overlay.packages.${pkgs.stdenv.hostPlatform.system}.emacs-igc-pgtk;
      config = "";
      defaultInitFile = false;
      alwaysEnsure = true;
      extraEmacsPackages = epkgs: [ epkgs.vterm ];
    })
  ];
}
