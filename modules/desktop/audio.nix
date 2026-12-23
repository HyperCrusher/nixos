{ pkgs, ... }:

{
  security.rtkit.enable = true;

  environment.systemPackages = [ pkgs.pipewire.jack ];

  boot.extraModprobeConfig = ''
    options snd_hda_intel power_save=0 power_save_controller=N
  '';

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber = {
      enable = true;
      extraConfig."10-no-suspend" = {
        "monitor.alsa.rules" = [
          {
            matches = [ { "node.name" = "~alsa_output.*"; } ];
            actions.update-props = {
              "session.suspend-timeout-seconds" = 0;
              "dither.method" = "wannamaker3";
              "dither.noise" = 2;
            };
          }
        ];
      };
    };
  };
}
