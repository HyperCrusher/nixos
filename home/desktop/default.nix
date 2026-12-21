{ config, ... }:

{
  imports = [
    ./hyprland.nix
  ];

  xdg.configFile = {
    "ghostty/config".source = ./ghostty/config;
    "rofi/config.rasi".source = ./rofi/config.rasi;
    "rofi/tokyonight.rasi".source = ./rofi/tokyonight.rasi;
    "Thunar/uca.xml".source = ./thunar/uca.xml;
  };

  xdg.userDirs = {
    enable = true;
    createDirectories = true;
    setSessionVariables = false;
    download = "${config.home.homeDirectory}/Downloads";
    pictures = "${config.home.homeDirectory}/Pictures";
    extraConfig.REPOS = "${config.home.homeDirectory}/Repos";
    desktop = null;
    documents = null;
    music = null;
    publicShare = null;
    templates = null;
    videos = null;
  };

  services.polkit-gnome.enable = true;

  qt = {
    enable = true;
    platformTheme.name = "gtk3";
    style.name = "breeze";
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "x-scheme-handler/http" = "brave-browser.desktop";
      "x-scheme-handler/https" = "brave-browser.desktop";
      "text/html" = "brave-browser.desktop";
      "application/pdf" = "brave-browser.desktop";
      "image/png" = "brave-browser.desktop";
      "image/jpeg" = "brave-browser.desktop";
      "image/gif" = "brave-browser.desktop";
      "image/webp" = "brave-browser.desktop";
      "image/svg+xml" = "brave-browser.desktop";
      "inode/directory" = "thunar.desktop";
      "text/plain" = "emacs.desktop";
      "video/mp4" = "mpv.desktop";
      "video/x-matroska" = "mpv.desktop";
      "video/webm" = "mpv.desktop";
      "audio/mpeg" = "mpv.desktop";
      "audio/flac" = "mpv.desktop";
      "audio/ogg" = "mpv.desktop";
    };
  };

  programs.git = {
    enable = true;
    settings = {
      user.name = "Hyper";
      user.email = "hypercrusher@proton.me";
      init.defaultBranch = "master";
    };
  };

  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
  };
}
