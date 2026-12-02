{ lib, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/common.nix
    ../../modules/programs/laptop.nix
  ];

  boot.initrd.luks.devices."luks-3cc56da5-7bde-446f-9a79-6c630a4252ea".device = "/dev/disk/by-uuid/3cc56da5-7bde-446f-9a79-6c630a4252ea";

  networking.hostName = "laptop";

  system.stateVersion = "25.11";
}
