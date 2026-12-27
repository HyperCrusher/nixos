{ config, pkgs, ... }:

let
  emacsFrame = pkgs.writeShellScriptBin "emacs-frame" ''
    exec emacsclient --create-frame --alternate-editor="" "$@"
  '';
in
{
  home.file.".emacs.d".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Repos/nixos/home/editors/emacs";

  xdg.desktopEntries = {
    emacs = {
      name = "Emacs";
      genericName = "Text Editor";
      exec = "${emacsFrame}/bin/emacs-frame %F";
      icon = "emacs";
      terminal = false;
      type = "Application";
      categories = [
        "Development"
        "TextEditor"
      ];
    };

    emacsclient = {
      name = "Emacs (Client)";
      exec = "emacsclient %F";
      noDisplay = true;
    };
  };
}
