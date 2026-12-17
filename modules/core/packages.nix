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
