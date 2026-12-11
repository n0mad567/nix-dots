{ pkgs, ... }:

{
  nixpkgs.config.allowUnfree = true;
  environment.systemPackages = with pkgs; [
    #core utils
    wget
    tree
    btop
    usbutils
    tmux
    lsof
    file
    unzip

    #user apps
    jq
    discord
    qemu
    ungoogled-chromium
    onlyoffice-desktopeditors

    #sync
    syncthing

    #local AI
    llama-cpp-vulkan
    vulkan-tools
    mesa
    docker
  ];

  # Syncthing starts at boot as a service running as fletcher.
  # It uses the existing per-user config in ~/.local/state/syncthing (set up by
  # the GUI) rather than a NixOS-managed config, so folders, devices and GUI
  # settings stay as they are. Syncthing listens on all interfaces, so it
  # reaches the other machines over the tailnet (needs the ports below open,
  # since tailscale0 is not a trusted interface).
  services.syncthing = {
    enable = true;
    user = "fletcher";
    group = "users";
    configDir = "/home/fletcher/.local/state/syncthing";
    openDefaultPorts = true;
  };
}
