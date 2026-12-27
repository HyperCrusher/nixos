{ config, inputs, ... }:

let
  palette = import ../../palette.nix;
in
{
  imports = [
    ./hyprland.nix
    ./emacs.nix
    ./brave.nix
    ./protonvpn.nix
  ];

  xdg.configFile = {
    "ghostty/config".source = ./ghostty/config;
    "rofi/config.rasi".source = ./rofi/config.rasi;
    "rofi/tokyonight.rasi".source = ./rofi/tokyonight.rasi;
    "Thunar/uca.xml".source = ./thunar/uca.xml;
  };

  services.mako = {
    enable = true;
    settings = {
      font = "JetBrainsMono Nerd Font 11";
      background-color = "#${palette.bgLight}";
      text-color = "#${palette.fgDark}";
      border-color = "#${palette.blue}";
      border-size = 2;
      border-radius = 8;
      padding = "12";
      margin = "12";
      width = 360;
      default-timeout = 15000;
      ignore-timeout = true;
      "urgency=low".border-color = "#${palette.grayDark}";
      "urgency=critical" = {
        border-color = "#${palette.red}";
        default-timeout = 0;
      };
      "app-name=\"NetworkManager Applet\"".invisible = 1;
    };
  };

  dconf.enable = false;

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
      "x-scheme-handler/http" = "brave-origin.desktop";
      "x-scheme-handler/https" = "brave-origin.desktop";
      "text/html" = "brave-origin.desktop";
      "application/pdf" = "brave-origin.desktop";
      "image/png" = "brave-origin.desktop";
      "image/jpeg" = "brave-origin.desktop";
      "image/gif" = "brave-origin.desktop";
      "image/webp" = "brave-origin.desktop";
      "image/svg+xml" = "brave-origin.desktop";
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
    signing = {
      format = "ssh";
      key = "~/.ssh/id_github.pub";
      signByDefault = true;
    };
    settings = {
      user.name = "Hyper";
      user.email = "hypercrusher@proton.me";
      init.defaultBranch = "master";
      gpg.ssh.allowedSignersFile = "~/.ssh/allowed_signers";
    };
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."github.com" = {
      IdentityFile = "~/.ssh/id_github";
      IdentitiesOnly = "yes";
      StrictHostKeyChecking = "accept-new";
    };
  };

  home.file.".ssh/id_github.pub".source = inputs.nix-secrets + "/github_ssh_key.pub";
  home.file.".ssh/allowed_signers".text =
    "hypercrusher@proton.me " + builtins.readFile (inputs.nix-secrets + "/github_ssh_key.pub");

  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
  };
}
