{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    python3
    uv
    gcc
    vscode
    neovim
    arduino-ide
    gnumake
    cmake
    openssl
    opencode
  ];

  programs.virt-manager.enable = true;
  virtualisation.libvirtd.enable = true;

  virtualisation.docker.enable = true;

  services.tailscale.enable = true;


}
