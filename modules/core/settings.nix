{ pkgs, machine, ... }:

{
  networking.hostName = machine;
  networking.firewall.enable = true;
  networking.firewall.checkReversePath = "loose";

  time.timeZone = "America/Phoenix";

  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocales = [ "ja_JP.UTF-8/UTF-8" ];

  programs.zsh.enable = true;
  programs.zsh.enableCompletion = false;
  users.defaultUserShell = pkgs.zsh;

  environment.variables.EDITOR = "nvim";
  environment.localBinInPath = true;

  security.sudo = {
    execWheelOnly = true;
    wheelNeedsPassword = false;
  };

  zramSwap.enable = true;

  boot.tmp.cleanOnBoot = true;

  services.journald.settings.Journal.SystemMaxUse = "500M";

  services.fstrim.enable = true;
  services.fwupd.enable = true;
}
