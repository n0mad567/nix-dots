{ ... }:

{
  imports = [
    ./system/bluetooth.nix
    ./system/nix.nix
    ./system/boot.nix
    ./system/networking.nix
    ./system/locale.nix
    ./system/users.nix
    ./system/fonts.nix

    ./desktop/hyprland.nix
    ./desktop/audio.nix
    ./desktop/sddm.nix
    ./desktop/environment.nix

    ./programs/apps.nix
    ./programs/development.nix
    ./programs/gaming.nix

    ./development
  ];
}
