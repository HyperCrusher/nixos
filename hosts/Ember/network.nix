{ ... }:

{
  networking.networkmanager = {
    enable = true;
    unmanaged = [ "type:wifi" ];
  };

  networking.enableIPv6 = true;

  hardware.bluetooth.enable = true;
  services.blueman.enable = true;
}
