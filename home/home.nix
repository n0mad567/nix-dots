{ config, pkgs, lib, host, inputs, ... }:

let
  # The waybar config is a shared JSONC file. The AI toggle lives in the
  # desktop panel only, so non-desktop hosts get the AI bits stripped out.
  waybarConfig = builtins.readFile ./waybar/config;
  customAiBlock = "        \"custom/ai\": {\n            \"exec\": \"~/.config/waybar/scripts/toggle-ai.sh status\",\n            \"return-type\": \"json\",\n            \"interval\": 5,\n            \"on-click\": \"~/.config/waybar/scripts/toggle-ai.sh toggle\",\n            \"tooltip\": \"click to toggle local AI stack\"\n        },\n";
  waybarConfigHost =
    if host == "desktop" then waybarConfig
    else builtins.replaceStrings [
      ",\"custom/ai\","
      customAiBlock
    ] [
      ","
      ""
    ] waybarConfig;

  # hypridle is not started on the desktop host, so drop its autostart line.
  hyprlandLua = builtins.readFile ./hypr/hyprland.lua;
  hyprlandLuaHost =
    if host == "desktop" then
      builtins.replaceStrings ["    hl.exec_cmd(\"hypridle\")\n"] [""] hyprlandLua
    else hyprlandLua;
in
{
  home.username = "fletcher";
  home.homeDirectory = "/home/fletcher";

  imports = [
    ./zen.nix
    ./development.nix
  ];

  home.stateVersion = "25.11";

  # OnlyOffice only picks up user-level fonts, so deploy the core fonts
  # (including Times New Roman) into ~/.local/share/fonts.
  xdg.dataFile."fonts" = {
    source = "${pkgs.corefonts}/share/fonts";
  };

  programs.home-manager.enable = true;

  # Force dark mode for GTK apps (works for both GTK3 and GTK4).
  xdg.configFile."gtk-3.0/settings.ini" = {
    text = "[Settings]\ngtk-application-prefer-dark-theme=true\n";
    force = true;
  };
  xdg.configFile."gtk-4.0/settings.ini" = {
    text = "[Settings]\ngtk-application-prefer-dark-theme=true\n";
    force = true;
  };

  xdg.configFile."hypr".source = ./hypr;
  xdg.configFile."hypr/hyprland.lua" = {
    text = hyprlandLuaHost;
    force = true;
  };

  xdg.configFile."waybar/config" = {
    text = waybarConfigHost;
    force = true;
  };
  xdg.configFile."waybar/style.css" = {
    source = ./waybar/style.css;
    force = true;
  };
  xdg.configFile."waybar/scripts" = {
    source = ./waybar/scripts;
    force = true;
  };

  xdg.configFile."kitty".source = ./kitty;

  xdg.configFile."wofi".source = ./wofi;

  xdg.configFile."fastfetch".source = ./fastfetch;

  # OpenCode: theme, skills, and cli.json are managed; models, api keys, and
  # model connection settings stay local in ~/.config/opencode/.
  xdg.configFile."opencode/cli.json" = {
    source = ./opencode/cli.json;
    force = true;
  };

  xdg.configFile."opencode/themes" = {
    source = ./opencode/themes;
    force = true;
  };

  xdg.configFile."opencode/skills" = {
    source = ./opencode/skills;
    force = true;
  };

  xdg.configFile."wal/templates/hyprlock-colors.conf".source = ./hypr/hyprlock-colors.conf.template;

  programs.bash = {
  enable = true;
  initExtra = ''
    if [[ -n "$KITTY_WINDOW_ID" && "$SHLVL" -eq 1 ]]; then
      fastfetch
    fi
  '';
  };

  home.packages = with pkgs; [
    #home
    libnotify
    git
    vim
    blueman
    playerctl
    brightnessctl
    hyprlock
    kitty
    wofi
    waybar
    hyprpicker
    pywal
    awww
    bibata-cursors
    nautilus
    pavucontrol
    fastfetch
    slurp
    swappy
    grim
    wl-clipboard
  ] ++ lib.optional (host != "desktop") hypridle;

}
