{ pkgs, ... }:

{
  nixpkgs.config.joypixels.acceptLicense = true;

  fonts = {
    packages = with pkgs; [
      source-han-sans-vf-otf
      source-sans-pro
      office-code-pro
      cantarell-fonts
      nerd-fonts.fira-code
      nerd-fonts.inconsolata
      nerd-fonts.iosevka
      nerd-fonts.jetbrains-mono
      nerd-fonts.liberation
      nerd-fonts.symbols-only
      nerd-fonts.terminess-ttf
      nerd-fonts.sauce-code-pro
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-color-emoji
      baekmuk-ttf
      ttf-bitstream-vera
      comic-mono
      dejavu_fonts
      joypixels
      liberation_ttf
      corefonts
      vista-fonts
      open-sans
    ];

    fontconfig.defaultFonts = {
      sansSerif = [
        "DejaVu Sans"
        "Noto Sans CJK JP"
      ];
      serif = [
        "DejaVu Serif"
        "Noto Serif CJK JP"
      ];
      monospace = [
        "DejaVu Sans Mono"
        "Noto Sans Mono CJK JP"
      ];
    };
  };
}
