{ lib, ... }:

{
  home.activation.seedBravePreferences = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    profile="$HOME/.config/BraveSoftware/Brave-Origin/Default"
    if [ ! -d "$profile" ] && [ ! -v DRY_RUN ]; then
      mkdir -p "$profile"
      cp ${./brave/preferences.json} "$profile/Preferences"
      chmod 600 "$profile/Preferences"
    fi
  '';
}
