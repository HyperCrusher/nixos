{ ... }:

{
  programs.direnv = {
    enable = true;
    silent = true;
    nix-direnv.enable = true;
    settings.whitelist.prefix = [ "/home/Hyper/Repos" ];
  };
}
