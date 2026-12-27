{ ... }:

{
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    settings.whitelist.prefix = [ "/home/Hyper/Repos" ];
  };
}
