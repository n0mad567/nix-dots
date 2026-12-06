{ inputs, config, pkgs, lib, ... }:

let
  # Reuse home-manager's Firefox mkFirefoxModule, which provides the profile
  # management, policies, user.js generation, and package wrapper plumbing.
  mkFirefoxModule = import (inputs.home-manager.outPath + "/modules/programs/firefox/mkFirefoxModule.nix");

  # Wrap the unwrapped zen package ourselves (mirroring the flake's wrapper)
  # so home-manager can apply policies and the config path to the package.
  unwrapped = inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.zen-browser-unwrapped;
  wrapped = pkgs.wrapFirefox (unwrapped // { version = unwrapped.firefoxVersion; }) {
    pname = "zen-browser";
    version = unwrapped.version;
  };
in
{
  imports = [
    (mkFirefoxModule {
      modulePath = [ "programs" "zen-browser" ];
      name = "Zen Browser";
      description = "A privacy-focused, Firefox-based browser.";
      wrappedPackageName = "zen-browser";
      unwrappedPackageName = "zen-browser-unwrapped";
      platforms = {
        linux = {
          configPath = "${config.xdg.configHome}/zen";
        };
        darwin = {
          configPath = "Library/Application Support/Zen Browser";
          defaultsId = "org.mozilla.zen";
        };
      };
    })
  ];

  programs.zen-browser = {
    enable = true;

    package = wrapped;

    policies = {
      # Zen does not update itself under NixOS (the flake unwrapped package
      # also sets this); let NixOS own updates.
      DisableAppUpdate = true;

      ExtensionSettings = {
        # Use normal_installed so extensions can be disabled/removed from the UI.
        "uBlock0@raymondhill.net" = {
          installation_mode = "normal_installed";
          private_browsing = true;
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
        };
        "sponsorBlocker@ajay.app" = {
          installation_mode = "normal_installed";
          private_browsing = true;
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/sponsorblock/latest.xpi";
        };
        "firefox@tampermonkey.net" = {
          installation_mode = "normal_installed";
          private_browsing = true;
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/tampermonkey/latest.xpi";
        };
        "jid1-ZAdIEUB7XOzOJw@jetpack" = {
          installation_mode = "normal_installed";
          private_browsing = true;
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/duckduckgo-for-firefox/latest.xpi";
        };
        "{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
          installation_mode = "normal_installed";
          private_browsing = true;
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/{446900e4-71c2-419f-a6a7-df9c091e268b}";
        };
        "{91aa3897-2634-4a8a-9092-279db23a7689}" = {
          installation_mode = "normal_installed";
          private_browsing = true;
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/zen-internet/latest.xpi";
        };
      };
    };

    profiles.default = {
      id = 0;
      name = "Default Profile";
      # Keep the existing profile directory so the current prefs, bookmarks,
      # storage, and synced data are preserved.
      path = "ax9bkx8m.Default Profile";
      isDefault = true;

      # Non-personal Zen / transparency preferences, plus the dark-mode pin.
      # Personal data such as bookmarks, downloads, sync username, and workspaces
      # are intentionally left to the browser.
      settings = {
        # Background transparency
        "zen.widget.linux.transparency" = true;
        "browser.tabs.allow_transparent_browser" = true;
        "mod.sameerasw.zen_transparent_sidebar_enabled" = true;
        "mod.sameerasw.zen_transparent_glance_enabled" = true;
        "mod.sameerasw.zen_transparency_color" = "#00000069";
        "mod.sameerasw.zen_bg_blur" = "3px";
        "mod.sameerasw.zen_bg_opacity" = "0.8";
        "mod.sameerasw.zen_bg_img_enabled" = false;
        "mod.sameerasw.zen_bg_color_enabled" = false;
        "mod.sameerasw.zen_bg_img_not_fullscreen" = false;

        # Sidebar + animations
        "mod.sameerasw.zen_compact_sidebar_width" = "165px";
        "mod.sameerasw.zen_no_shadow" = false;
        "mod.sameerasw.zen_tab_switch_anim" = true;
        "mod.sameerasw.zen_trackpad_anim" = false;
        "mod.sameerasw.zen_urlbar_zoom_anim" = false;
        "mod.sameerasw_zen_animations" = "1";
        "mod.sameerasw_zen_compact_sidebar_type" = "0";
        "mod.sameerasw_zen_empty_tab_logo" = "0";
        "mod.sameerasw_zen_light_tint" = "2";

        # Force dark mode (was previously unmanaged/per-browser).
        "ui.systemUsesDarkTheme" = 1;
        "mod.sameerasw.zen_notab_img_opacity" = "1";
        "mod.sameerasw.zen_notab_img_size" = "150px";

        # Glance / window layout
        "zen.glance.activation-method" = "alt";
        "zen.view.compact.enable-at-startup" = false;
        "zen.view.grey-out-inactive-windows" = false;
        "zen.view.window.scheme" = 0;
        "sidebar.visibility" = "hide-on-close";
      };
    };
  };
}
