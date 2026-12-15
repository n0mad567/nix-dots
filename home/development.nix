# Development Lab — deploys the three Wofi drun desktop files and the global
# VS Code tasks, all pointed at ~/nix-dots/modules/development/.
{ pkgs, ... }:

{
  xdg.dataFile = {
    "applications/Android Development.desktop".source = "${../modules/development/desktops}/Android Development.desktop";
    "applications/Windows Development.desktop".source = "${../modules/development/desktops}/Windows Development.desktop";
    "applications/Linux Development.desktop".source = "${../modules/development/desktops}/Linux Development.desktop";
  };

  xdg.configFile."Code/User/tasks.json" = {
    source = ../modules/development/tasks/global-tasks.json;
    force = true;
  };
}
