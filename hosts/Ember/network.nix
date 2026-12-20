{ ... }:

{
  networking.networkmanager = {
    enable = true;
    unmanaged = [ "type:wifi" ];
  };

  networking.enableIPv6 = true;

  systemd.services.NetworkManager-wait-online.enable = false;

  hardware.bluetooth.enable = true;
  services.blueman.enable = true;
}
