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

    # Development Lab: Android emulator + adb + avdmanager
    androidenv.androidPkgs.all.packages.emulator
    androidenv.androidPkgs.all.packages.platform-tools
    androidenv.androidPkgs.all.packages.cmdline-tools

    # Development Lab: Windows VM
    qemu_kvm
    virtiofsd
    virt-viewer
    virt-manager
  ];

  programs.virt-manager.enable = true;
  virtualisation.libvirtd.enable = true;

  virtualisation.docker.enable = true;

  services.tailscale.enable = true;
}
