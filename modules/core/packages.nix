{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    git
    lazygit
    bottom
    stow
    bat
    eza
    fd
    fzf
    gh
    jq
    lemmeknow
    man-pages
    man-pages-posix
    pfetch
    (removeAttrs python3 [ "doc" ])
    ripgrep
    rsync
    tealdeer
    tree
    wget
    curl
    smartmontools
  ];

  programs.neovim = {
    enable = true;
    viAlias = true;
    vimAlias = true;
  };
}
