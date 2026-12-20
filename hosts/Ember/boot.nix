{ pkgs, ... }:

{
  boot = {
    kernelPackages = pkgs.linuxPackages_zen;

    supportedFilesystems = [
      "ntfs"
      "btrfs"
    ];

    loader = {
      efi.canTouchEfiVariables = true;
      timeout = 30;

      grub = {
        enable = true;
        device = "nodev";
        efiSupport = true;
        useOSProber = true;
        configurationLimit = 8;
        timeoutStyle = "menu";
      };
    };
  };

  powerManagement.cpuFreqGovernor = "performance";
}
