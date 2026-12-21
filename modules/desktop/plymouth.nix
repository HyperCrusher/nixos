{ pkgs, machine, ... }:

let
  fg = "#c0caf5";
  rings =
    (pkgs.adi1090x-plymouth-themes.override { selected_themes = [ "rings" ]; }).overrideAttrs
      (old: {
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.imagemagick ];
        installPhase = old.installPhase + ''
          theme=$out/share/plymouth/themes/rings
          for f in $theme/*.png; do
            magick "$f" -colorspace gray -alpha copy -fill '${fg}' -colorize 100 "$f"
          done
          sed -i \
            -e 's/Image.Text(\(.*\), 1, 1, 1)/Image.Text(\1, 0.753, 0.792, 0.961)/' \
            -e '1i Window.SetBackgroundTopColor(0.086, 0.086, 0.118);' \
            -e '1i Window.SetBackgroundBottomColor(0.086, 0.086, 0.118);' \
            $theme/rings.script
          cat >> $theme/rings.script <<'EOF'

          boot.text = String("Booting the ${machine} System");
          boot.len = boot.text.Length();
          boot.shown = 0;
          boot.sprite = Sprite();
          boot.sprite.SetZ(10);
          lift = screen.half.h / 5;
          flyingman_sprite.SetY(screen.half.h - flyingman_image[0].GetHeight() / 2 - lift);

          fun typing_callback() {
            refresh_callback();
            if (progress % 3 == 0 && boot.shown < boot.len)
              boot.shown++;
            cursor = "_";
            if (boot.shown == boot.len && Math.Int(progress / 25) % 2 == 1)
              cursor = " ";
            boot.image = Image.Text(boot.text.SubString(0, boot.shown) + cursor, 0.753, 0.792, 0.961, 1, "DejaVu Sans Mono 16");
            boot.sprite.SetImage(boot.image);
            boot.sprite.SetX(screen.half.w - boot.image.GetWidth() / 2);
            boot.sprite.SetY(screen.half.h + flyingman_image[0].GetHeight() / 2 + 24 - lift);
          }
          Plymouth.SetRefreshFunction(typing_callback);

          fun status_callback(text) {
            status.image = Image.Text(text, 0.733, 0.604, 0.969, 1, "DejaVu Sans Mono 16");
            status.sprite = Sprite(status.image);
            status.sprite.SetZ(10);
            status.sprite.SetX(screen.half.w - status.image.GetWidth() / 2);
            status.sprite.SetY(screen.half.h + flyingman_image[0].GetHeight() / 2 + 24 - lift + status.image.GetHeight() * 2);
          }
          Plymouth.SetMessageFunction(status_callback);
          EOF
        '';
      });
in
{
  systemd.services.plymouth-quit.serviceConfig = {
    ExecStartPre = pkgs.writeShellScript "plymouth-min-time" ''
      up=$(cut -d. -f1 /proc/uptime)
      [ "$up" -ge 17 ] || sleep $((17 - up))
      ${pkgs.plymouth}/bin/plymouth display-message --text="Systems nominal"
      sleep 3
    '';
    ExecStart = [
      ""
      "${pkgs.plymouth}/bin/plymouth quit --retain-splash"
    ];
  };

  boot = {
    plymouth = {
      enable = true;
      theme = "rings";
      themePackages = [ rings ];
      font = "${pkgs.dejavu_fonts}/share/fonts/truetype/DejaVuSansMono.ttf";
    };
    consoleLogLevel = 3;
    kernelParams = [
      "quiet"
      "splash"
      "loglevel=3"
      "udev.log_level=3"
    ];
  };
}
