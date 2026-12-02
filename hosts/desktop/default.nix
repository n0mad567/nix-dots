{ lib, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/common.nix
  ];

  boot.initrd.luks.devices."cryptswap" = {
    device = "/dev/disk/by-uuid/1f216f2c-1da0-4388-93f6-94372f3beefb";
  };

  swapDevices = lib.mkForce [
    {
      device = "/dev/mapper/cryptswap";
    }
  ];

  networking.hostName = "desktop";

  system.stateVersion = "25.11";
}
