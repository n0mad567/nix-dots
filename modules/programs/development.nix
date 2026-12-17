{ pkgs, ... }:

{
  nixpkgs.config.android_sdk.accept_license = true;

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

    # Development Lab: Android SDK (cmdline-tools → avdmanager, platform-tools → adb, emulator)
    androidenv.androidPkgs.androidsdk

    # Development Lab: Windows VM
    qemu_kvm
    swtpm
    virtiofsd
    virt-viewer
    virt-manager
  ];

  programs.virt-manager.enable = true;
  virtualisation.libvirtd.enable = true;

  virtualisation.docker.enable = true;

  services.tailscale.enable = true;
}
