let
  mapperName = "nbook-root";
  subvolumes = { "/" = "@"; "/home" = "@home"; };
in
{
  boot.initrd = {
    systemd.enable = true;
    luks.devices.${mapperName} = {
      allowDiscards = false;
      # Detach the encrypted device after the root filesystem is unmounted.
      crypttabExtraOpts = [ "x-initrd.attach" ];
    };
  };

  fileSystems = builtins.mapAttrs (_: subvolume: {
    device = "/dev/mapper/${mapperName}";
    fsType = "btrfs";
    options = [ "subvol=${subvolume}" "compress=zstd:3" ];
  }) subvolumes // {
    "/boot" = {
      fsType = "vfat";
      options = [ "umask=0077" ];
    };
  };
}
