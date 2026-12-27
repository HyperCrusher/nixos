{ ... }:

let
  palette = import ../../palette.nix;
in
{
  console = {
    earlySetup = true;
    keyMap = "us";
    font = "Lat2-Terminus16";
    colors = [
      palette.bg
      palette.redDark
      palette.green
      palette.orange
      palette.blue
      palette.purple
      palette.teal
      palette.fg
      palette.fgDark
      palette.redDark
      palette.green
      palette.orange
      palette.blue
      palette.purple
      palette.teal
      palette.fg
    ];
  };
}
