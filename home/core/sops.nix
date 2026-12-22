{
  inputs,
  lib,
  pkgs,
  config,
  ...
}:

let
  agePluginYubikey = pkgs.writeShellScriptBin "age-plugin-yubikey" ''
    if [[ "''${1:-}" == --age-plugin=* ]]; then
      export WAYLAND_DISPLAY="''${WAYLAND_DISPLAY:-wayland-1}"
      export XDG_RUNTIME_DIR="''${XDG_RUNTIME_DIR:-/run/user/$(${pkgs.coreutils}/bin/id -u)}"
      css="$(${pkgs.coreutils}/bin/mktemp)"
      cat > "$css" <<'CSS'
    window, box { background-color: #16161e; }
    label { color: #c0caf5; }
    CSS
      (
        ${pkgs.coreutils}/bin/sleep 1
        exec ${pkgs.yad}/bin/yad --undecorated --no-buttons --skip-taskbar --fixed --borders=40 \
          --text-align=center \
          --title=unlock-secrets --css="$css" \
          --text=$'<span font="DejaVu Sans Mono 24">Touch key\nto unlock\nsystem secrets<span foreground="#ff9e64">_</span></span>'
      ) 2>/dev/null &
      prompt=$!
      trap 'kill "$prompt" 2>/dev/null; ${pkgs.coreutils}/bin/rm -f "$css"' EXIT
    fi
    ${pkgs.age-plugin-yubikey}/bin/age-plugin-yubikey "$@"
  '';

  unlockSecrets = pkgs.writeShellScriptBin "unlock-secrets" ''
    [ -e "$HOME/.config/sops-nix/secrets/github_ssh_key" ] && exit 0
    for _ in 1 2 3 4 5 6 7 8; do
      systemctl --user restart sops-nix && exit 0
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
    defaultSopsFile = inputs.nix-secrets + "/secrets/personal.yaml";
    age = {
      keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
      plugins = [ agePluginYubikey ];
    };
    secrets.deepseek_api_key = { };
    secrets.github_ssh_key.path = "${config.home.homeDirectory}/.ssh/id_github";
    templates.authinfo = {
      path = "${config.home.homeDirectory}/.authinfo";
      content = ''
        machine api.deepseek.com login apikey password ${config.sops.placeholder.deepseek_api_key}
      '';
    };
  };
}
