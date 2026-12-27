{
  pkgs,
  lib,
  machine,
  ...
}:

let
  palette = import ../../palette.nix;
  node = lib.toUpper machine;
  mono = "${pkgs.dejavu_fonts}/share/fonts/truetype/DejaVuSansMono.ttf";
  theme =
    pkgs.runCommand "grub-theme-${machine}"
      {
        nativeBuildInputs = [
          pkgs.imagemagick
          pkgs.grub2
        ];
      }
      ''
        mkdir -p $out
        grub-mkfont -s 16 -o $out/mono16.pf2 ${mono}
        grub-mkfont -s 24 -o $out/mono24.pf2 ${mono}

        magick -size 1x4 xc:'#${palette.bg}' -fill '#131319' -draw 'rectangle 0,0 0,1' PNG24:scan.png
        magick -size 2560x1440 tile:scan.png \
          -fill '#${palette.bgLight}' -draw 'rectangle 0,1372 2560,1410' \
          -fill '#${palette.bg}' -draw 'rectangle 0,1386 2560,1396' \
          -fill 'rgba(187,154,247,0.55)' -draw 'rectangle 0,1376 1640,1378' \
          -fill 'rgba(125,207,255,0.55)' -draw 'rectangle 96,1380 1736,1382' \
          -fill 'rgba(187,154,247,0.40)' -draw 'rectangle 1900,1398 2560,1400' \
          -fill 'rgba(125,207,255,0.40)' -draw 'rectangle 1820,1402 2480,1404' \
          -fill 'rgba(125,207,255,0.45)' -draw 'rectangle 0,1406 420,1408' \
          -fill 'rgba(187,154,247,0.30)' -draw 'rectangle 1700,126 2560,128' \
          -fill 'rgba(125,207,255,0.30)' -draw 'rectangle 1760,130 2560,131' \
          PNG24:$out/background.png

        magick -size 8x8 xc:'rgba(125,207,255,0.22)' PNG32:select.png
        for p in c n s e w ne nw se sw; do cp select.png $out/select_$p.png; done

        cat > $out/theme.txt <<EOF
        desktop-image: "background.png"
        desktop-image-scale-method: "crop"
        desktop-color: "#${palette.bg}"
        terminal-font: "DejaVu Sans Mono Regular 16"
        terminal-box: "select_*.png"
        terminal-left: "25%"
        terminal-top: "36%"
        terminal-width: "50%"
        terminal-height: "34%"
        terminal-border: "0"
        title-text: ""

        + label { left = 0 top = 16% width = 100% align = "center" color = "#${palette.purple}" font = "DejaVu Sans Mono Regular 24" text = "${node} // NEBULA-CLASS ORBITAL NODE" }
        + label { left = 0 top = 21% width = 100% align = "center" color = "#${palette.gray}" font = "DejaVu Sans Mono Regular 16" text = "ACCESS LEVEL: ROOT        LOCKOUT: BYPASSED" }
        + label { left = 0 top = 26% width = 100% align = "center" color = "#${palette.fg}" font = "DejaVu Sans Mono Regular 16" text = "select system to override_" }

        + label { left = 22% top = 32% width = 56% align = "left"  color = "#${palette.cyan}" font = "DejaVu Sans Mono Regular 24" text = "⌜" }
        + label { left = 22% top = 32% width = 56% align = "right" color = "#${palette.cyan}" font = "DejaVu Sans Mono Regular 24" text = "⌝" }
        + label { left = 22% top = 70% width = 56% align = "left"  color = "#${palette.cyan}" font = "DejaVu Sans Mono Regular 24" text = "⌞" }
        + label { left = 22% top = 70% width = 56% align = "right" color = "#${palette.cyan}" font = "DejaVu Sans Mono Regular 24" text = "⌟" }

        + boot_menu {
          left = 25%
          top = 36%
          width = 50%
          height = 34%
          item_font = "DejaVu Sans Mono Regular 16"
          item_color = "#${palette.fgDark}"
          selected_item_color = "#${palette.cyan}"
          selected_item_pixmap_style = "select_*.png"
          item_height = 36
          item_padding = 8
          item_spacing = 6
          icon_width = 0
          icon_height = 0
          item_icon_space = 0
          scrollbar = false
        }

        + label { id = "__timeout__" left = 0 top = 78% width = 100% align = "center" color = "#${palette.orange}" font = "DejaVu Sans Mono Regular 16" text = "FORCE UPLOAD IMMINENT · abort window closing" }
        + progress_bar {
          id = "__timeout__"
          left = 25%
          top = 82%
          width = 50%
          height = 18
          fg_color = "#${palette.cyan}"
          bg_color = "#${palette.bgBlue}"
          border_color = "#${palette.bg}"
          show_text = false
        }

        + label { left = 0 top = 90% width = 100% align = "center" color = "#${palette.grayDark}" font = "DejaVu Sans Mono Regular 16" text = "↑↓ cycle   ⏎ jack in   e tamper   c raw shell" }
        EOF
      '';
in
{
  boot.loader.grub = {
    inherit theme;
    splashImage = null;
    backgroundColor = "#${palette.bg}";
    gfxmodeEfi = "2560x1440,1920x1080,auto";
    extraPerEntryConfig = ''
      echo "> handshake with ${node} accepted"
      sleep 1
      echo "> pulling kernel image..."
    '';
    extraEntries = ''
      menuentry "FIRMWARE" --class firmware {
        fwsetup
      }
    '';
    extraInstallCommands = ''
      ${pkgs.gnused}/bin/sed -i \
        -e 's/^menuentry "NixOS" /menuentry "${node} · live node" /' \
        -e 's/^submenu "NixOS - All configurations" /submenu "PRIOR ORBITS · rollback vectors" /' \
        -e 's/^menuentry "FIRMWARE" /menuentry "FIRMWARE · hardware override" /' \
        -e "s/^menuentry 'Windows[^']*' /menuentry 'CORPO VESSEL · [QUARANTINED] beacon-live' /" \
        -e 's/menuentry "NixOS - Configuration \([0-9]*\) (\(.*\))" /menuentry "orbit \1 · \2" /' \
        -e '/^  initrd /a\  echo "> jacking in_"' \
        -e 's/^  initrd /  sleep 1\n  echo "> injecting initrd payload..."\n  initrd /' \
        -e "/^menuentry 'CORPO VESSEL/a\  echo '> boarding foreign vessel... telemetry live'" \
        /boot/grub/grub.cfg
    '';
  };
}
