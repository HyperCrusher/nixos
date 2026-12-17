{ pkgs, ... }:

let
  emacsFrame = pkgs.writeShellScriptBin "emacs-frame" ''
    exec emacsclient --create-frame --alternate-editor="" "$@"
  '';
in
{
  xdg.desktopEntries.emacs = {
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

  xdg.desktopEntries.emacsclient = {
    name = "Emacs (Client)";
    exec = "emacsclient %F";
    noDisplay = true;
  };
}
