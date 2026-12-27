{
  inputs,
  lib,
  pkgs,
  config,
  ...
}:

let
  palette = import ../../palette.nix;

  agePluginYubikey = pkgs.writeShellScriptBin "age-plugin-yubikey" ''
    if [[ "''${1:-}" == --age-plugin=* ]]; then
      export WAYLAND_DISPLAY="''${WAYLAND_DISPLAY:-wayland-1}"
      export XDG_RUNTIME_DIR="''${XDG_RUNTIME_DIR:-/run/user/$(${pkgs.coreutils}/bin/id -u)}"
      css="$(${pkgs.coreutils}/bin/mktemp)"
      cat > "$css" <<'CSS'
    window, box { background-color: #${palette.bg}; }
    label { color: #${palette.fg}; }
    CSS
      (
        ${pkgs.coreutils}/bin/sleep 1
        exec ${pkgs.yad}/bin/yad --undecorated --no-buttons --skip-taskbar --fixed --borders=40 \
          --text-align=center \
          --title=unlock-secrets --css="$css" \
          --text=$'<span font="DejaVu Sans Mono 24">Touch key\nto unlock\nsystem secrets<span foreground="#${palette.orange}">_</span></span>'
      ) 2>/dev/null &
      prompt=$!
      trap 'kill "$prompt" 2>/dev/null; ${pkgs.coreutils}/bin/rm -f "$css"' EXIT
    fi
    ${pkgs.age-plugin-yubikey}/bin/age-plugin-yubikey "$@"
  '';

  unlockKeyring =
    pkgs.writers.writePython3 "unlock-keyring" { libraries = [ pkgs.python3Packages.jeepney ]; }
      ''
        import sys
        from pathlib import Path

        from jeepney import DBusAddress, new_method_call
        from jeepney.io.blocking import open_dbus_connection
        from jeepney.wrappers import unwrap_msg

        SERVICE = "org.freedesktop.Secret.Service"
        INTERNAL = "org.gnome.keyring.InternalUnsupportedGuiltRiddenInterface"
        LABEL = "org.freedesktop.Secret.Collection.Label"

        daemon = DBusAddress("/org/freedesktop/secrets", "org.freedesktop.secrets")
        password = Path(sys.argv[1]).read_bytes().rstrip(b"\n")

        with open_dbus_connection() as bus:
            def call(interface, method, signature, *args):
                address = daemon.with_interface(interface)
                message = new_method_call(address, method, signature, args)
                return unwrap_msg(bus.send_and_get_reply(message))

            _, session = call(SERVICE, "OpenSession", "sv", "plain", ("s", ""))
            secret = (session, b"", password, "text/plain")
            keyring, = call(SERVICE, "ReadAlias", "s", "default")

            if keyring == "/":
                keyring, = call(
                    INTERNAL, "CreateWithMasterPassword", "a{sv}(oayays)",
                    {LABEL: ("s", "Default")}, secret
                )
                call(SERVICE, "SetAlias", "so", "default", keyring)
            else:
                call(
                    INTERNAL, "UnlockWithMasterPassword", "o(oayays)",
                    keyring, secret
                )
      '';

  sopsInstallSecrets =
    inputs.sops-nix.packages.${pkgs.stdenv.hostPlatform.system}.sops-install-secrets.overrideAttrs
      {
        patches = [
          (pkgs.fetchpatch {
            name = "decrypt-each-file-once.patch";
            url = "https://github.com/Mic92/sops-nix/commit/85a6614c04f535ad1aa58650bee37939e125c4d1.patch";
            hash = "sha256-3z28fdhqSKnDa9bpvWbyK8+4ilAIu74nYqyNlNyyx4c=";
          })
        ];
      };

  unlockSecrets = pkgs.writeShellScriptBin "unlock-secrets" ''
    secrets="$HOME/.config/sops-nix/secrets"
    [ -e "$secrets/github_ssh_key" ] && exec ${unlockKeyring} "$secrets/keyring_password"
    for _ in 1 2 3 4 5 6 7 8; do
      systemctl --user restart sops-nix && exec ${unlockKeyring} "$secrets/keyring_password"
    done
    ${pkgs.libnotify}/bin/notify-send -u critical "Secrets still locked" "Run unlock-secrets or press Super+U"
    exit 1
  '';
in
{
  imports = [ inputs.sops-nix.homeManagerModules.sops ];

  home.packages = [
    agePluginYubikey
    unlockSecrets
    pkgs.age
    pkgs.sops
  ];

  home.file.".config/sops/age/keys.txt".source = inputs.nix-secrets + "/yubikey-identity.txt";

  systemd.user.services.sops-nix.Install.WantedBy = lib.mkForce [ ];

  sops = {
    package = sopsInstallSecrets;
    defaultSopsFile = inputs.nix-secrets + "/secrets/personal.yaml";
    age = {
      keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
      plugins = [ agePluginYubikey ];
    };
    secrets.deepseek_api_key = { };
    secrets.keyring_password = { };
    secrets.github_ssh_key.path = "${config.home.homeDirectory}/.ssh/id_github";
    templates.authinfo = {
      path = "${config.home.homeDirectory}/.authinfo";
      content = ''
        machine api.deepseek.com login apikey password ${config.sops.placeholder.deepseek_api_key}
      '';
    };
  };
}
