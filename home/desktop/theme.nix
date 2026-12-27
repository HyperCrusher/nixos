{ ... }:

{
  qt = {
    enable = true;
    platformTheme.name = "gtk3";
    style.name = "breeze";
  };

  # dconf leaves a dead ~/.gvfs mount, which breaks dired
  dconf.enable = false;
}
