{ ... }:

{
  hardware.enableRedistributableFirmware = true;

  boot = {
    initrd.kernelModules = [ "amdgpu" ];
    kernelParams = [
      "video=DP-1:2560x1440@144"
      "video=DP-2:2560x1440@144"
    ];
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
}
