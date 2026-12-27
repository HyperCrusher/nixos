{ pkgs, machine, ... }:

let
  palette = import ../../palette.nix;
  rings =
    (pkgs.adi1090x-plymouth-themes.override { selected_themes = [ "rings" ]; }).overrideAttrs
      (old: {
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.imagemagick ];
        installPhase = old.installPhase + ''
          theme=$out/share/plymouth/themes/rings
          for f in $theme/*.png; do
            magick "$f" -colorspace gray -alpha copy -fill '#${palette.fg}' -colorize 100 "$f"
          done
          sed -i \
            -e 's/Image.Text(\(.*\), 1, 1, 1)/Image.Text(\1, 0.753, 0.792, 0.961)/' \
            -e '1i Window.SetBackgroundTopColor(0.086, 0.086, 0.118);' \
            -e '1i Window.SetBackgroundBottomColor(0.086, 0.086, 0.118);' \
            $theme/rings.script
          cat >> $theme/rings.script <<'EOF'

          boot.font = "DejaVu Sans Mono 16";
          mode = Plymouth.GetMode();
          boot.pre = String("Booting the ");
          boot.post = String(" System");
          boot.name = String("${machine}");
          if (mode == "reboot") {
            boot.pre = String("Cycling the ");
            boot.post = String(" core_");
          }
          if (mode == "shutdown") {
            boot.pre = String("Powering down the ");
            boot.post = String(" node_");
          }
          boot.len = boot.pre.Length() + boot.name.Length() + boot.post.Length();
          boot.shown = 0;
          boot.delay = 150;
          if (mode != "boot")
            boot.delay = 0;
          boot.sprite.pre = Sprite();
          boot.sprite.name = Sprite();
          boot.sprite.post = Sprite();
          boot.sprite.pre.SetZ(10);
          boot.sprite.name.SetZ(10);
          boot.sprite.post.SetZ(10);

          fun typed(text, start) {
            n = boot.shown - start;
            if (n < 0) n = 0;
            if (n > text.Length()) n = text.Length();
            return text.SubString(0, n);
          }

          fun place(sprite, text, r, g, b, x, y) {
            if (text == "") {
              sprite.SetOpacity(0);
              return 0;
            }
            image = Image.Text(text, r, g, b, 1, boot.font);
            sprite.SetImage(image);
            sprite.SetOpacity(1);
            sprite.SetX(x);
            sprite.SetY(y);
            return image.GetWidth();
          }

          fun typing_callback() {
            refresh_callback();
            if (progress > boot.delay && progress % 3 == 0 && boot.shown < boot.len)
              boot.shown++;
            cursor = "_";
            if ((boot.shown == boot.len || progress <= boot.delay) && Math.Int(progress / 25) % 2 == 1)
              cursor = " ";
            pre = typed(boot.pre, 0);
            name = typed(boot.name, boot.pre.Length());
            post = typed(boot.post, boot.pre.Length() + boot.name.Length());
            if (boot.shown < boot.pre.Length())
              pre = pre + cursor;
            else if (boot.shown < boot.pre.Length() + boot.name.Length())
              name = name + cursor;
            else
              post = post + cursor;
            glyph = Image.Text("M", 1, 1, 1, 1, boot.font).GetWidth();
            total = (pre.Length() + name.Length() + post.Length()) * glyph;
            x = screen.half.w - total / 2;
            y = screen.half.h + flyingman_image[0].GetHeight() / 2 + 24;
            x = x + place(boot.sprite.pre, pre, 0.753, 0.792, 0.961, x, y);
            x = x + place(boot.sprite.name, name, 1.0, 0.620, 0.392, x, y);
            place(boot.sprite.post, post, 0.753, 0.792, 0.961, x, y);
          }
          Plymouth.SetRefreshFunction(typing_callback);
          EOF
        '';
      });
in
{
  systemd.services.plymouth-quit.serviceConfig = {
    ExecStartPre = pkgs.writeShellScript "plymouth-min-time" ''
      up=$(cut -d. -f1 /proc/uptime)
      [ "$up" -ge 10 ] || sleep $((10 - up))
    '';
    ExecStart = [
      ""
      # a rebuild runs this with plymouth long gone, the dash ignores that
      "-${pkgs.plymouth}/bin/plymouth quit --retain-splash"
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
