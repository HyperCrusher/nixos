{ pkgs, inputs, ... }:

{
  environment.systemPackages = with pkgs; [
    inputs.gtk-themes.packages.${pkgs.stdenv.hostPlatform.system}.default
    gnome-themes-extra
    papirus-icon-theme
    kdePackages.breeze-icons
    libsForQt5.qt5ct
    kdePackages.qt6ct
  ];

  environment.sessionVariables = {
    GTK_THEME = "Tokyonight-Dark-BL";
    XCURSOR_THEME = "Qogir-cursors";
    QT_QPA_PLATFORMTHEME = "qt6ct";
  };

  programs.dconf = {
    enable = true;
    profiles.user.databases = [
      {
        settings."org/gnome/desktop/interface".cursor-theme = "Qogir-cursors";
      }
    ];
  };

  environment.etc = {
    "gtk-2.0/gtkrc".text = ''
      gtk-cursor-theme-name="Qogir-cursors"
    '';
    "xdg/gtk-3.0/settings.ini".text = ''
      [Settings]
      gtk-theme-name=Tokyonight-Dark-BL
      gtk-icon-theme-name=Tokyonight
      gtk-font-name=Source Sans Pro 12
      gtk-cursor-theme-name=Qogir-cursors
      gtk-cursor-theme-size=0
      gtk-toolbar-style=GTK_TOOLBAR_BOTH
      gtk-toolbar-icon-size=GTK_ICON_SIZE_LARGE_TOOLBAR
      gtk-button-images=1
      gtk-menu-images=1
      gtk-xft-antialias=1
      gtk-xft-hinting=1
      gtk-xft-hintstyle=hintfull
      gtk-xft-rgba=rgb
      gtk-application-prefer-dark-theme=1
      gtk-enable-animations=true
      gtk-primary-button-warps-slider=false
    '';
  };
}
