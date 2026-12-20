{ pkgs, lib, ... }:

let
  preferences = pkgs.writeText "brave-preferences" (
    builtins.toJSON {
      brave = {
        has_seen_brave_welcome_page = true;
        location_bar_is_wide = false;
        show_side_panel_button = false;
        top_site_suggestions_enabled = false;
        wayback_machine_enabled = false;
        web_view_rounded_corners = false;
        enable_window_closing_confirm = true;
        autofill_private_windows = false;
        tabs = {
          always_hide_tab_close_button = true;
          hover_mode = 2;
          mute_indicator_not_clickable = true;
          vertical_tabs_enabled = true;
          vertical_tabs_collapsed = true;
          vertical_tabs_expanded_state_per_window = false;
          vertical_tabs_expanded_width = 193;
          vertical_tabs_floating_enabled = false;
          vertical_tabs_hide_completely_when_collapsed = false;
          vertical_tabs_show_title_on_window = false;
        };
        sidebar = {
          hidden_built_in_items = [ ];
          sidebar_items = [
            {
              built_in_item_type = 3;
              type = 0;
            }
            {
              built_in_item_type = 4;
              type = 0;
            }
          ];
        };
        omnibox = {
          bookmark_suggestions_enabled = false;
          commander_suggestions_enabled = false;
        };
      };
      vertical_tabs = {
        collapsed_state = false;
        uncollapsed_width = 240;
      };
      bookmark_bar = {
        show_on_all_tabs = false;
        visibility_state = 2;
      };
      browser = {
        pin_pwa_install_button = false;
        split_view_drag_and_drop_enabled = false;
        theme.follows_system_colors = false;
      };
      tab_search.pinned_to_tabstrip = false;
      extensions.theme.id = "bakianbbbaibnicihafepcpnjfbdpmkh";
      NewTabPage.CustomizeChromeExplicitlyClosed = true;
      autofill = {
        credit_card_enabled = false;
        profile_enabled = false;
        payment_cvc_storage = false;
      };
      credentials_enable_service = false;
      credentials_enable_autosignin = false;
      https_first_balanced_mode_enabled = true;
      https_only_mode_enabled = false;
      privacy_sandbox.first_party_sets_enabled = false;
      intl.selected_languages = "en-US,en";
      spellcheck.dictionaries = [ "en-US" ];
    }
  );
in
{
  home.activation.seedBravePreferences = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    profile="$HOME/.config/BraveSoftware/Brave-Origin/Default"
    if [ ! -d "$profile" ] && [ ! -v DRY_RUN ]; then
      mkdir -p "$profile"
      cp ${preferences} "$profile/Preferences"
      chmod 600 "$profile/Preferences"
    fi
  '';
}
