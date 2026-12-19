{ config, ... }:

{
  home.file.".emacs.d".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Repos/nixos/home/editors/emacs";
}
