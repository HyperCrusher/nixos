{ config, pkgs, ... }:

{
  home.packages = with pkgs; [
    p7zip-rar
  ];

  programs.zsh = {
    enable = true;
    dotDir = "${config.xdg.configHome}/zsh";

    history = {
      path = "${config.xdg.configHome}/zsh/history";
      size = 50000;
      save = 50000;
      extended = true;
      share = true;
      expireDuplicatesFirst = true;
      ignoreDups = true;
      ignoreAllDups = true;
      findNoDups = true;
      ignoreSpace = true;
      saveNoDups = true;
    };

    antidote = {
      enable = true;
      plugins = [
        "zsh-users/zsh-autosuggestions kind:defer"
        "zsh-users/zsh-syntax-highlighting"
        "clarketm/zsh-completions kind:defer"
        "zsh-users/zsh-history-substring-search"
        "ChrisPenner/copy-pasta kind:defer"
        "mdumitru/fancy-ctrl-z kind:defer"
        "jeffreytse/zsh-vi-mode kind:defer"
      ];
    };

    shellAliases = {
      ls = "eza";
      lsa = "eza -a";
      lst = "eza --tree --level=2";
      lsta = "eza --tree --level=6";
      grep = "rg";
      rm = "rm -r --preserve-root";
      mkdir = "mkdir -pv";
      unzip = "7z x";
      chown = "chown --preserve-root";
      chmod = "chmod --preserve-root";
      chgrp = "chgrp --preserve-root";
      lsblk = "command lsblk --output name,label,size,rota,mountpoints,fstype";
    };

    initContent = builtins.readFile ./init.zsh;
  };

  programs.zoxide = {
    enable = true;
    options = [ "--cmd cd" ];
  };

  programs.oh-my-posh = {
    enable = true;
    settings = builtins.fromJSON (builtins.readFile ./omp.json);
  };
}
