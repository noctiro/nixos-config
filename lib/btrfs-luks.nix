# Shared defaults and Disko generator for GPT + LUKS2 + Btrfs layouts.
let
  defaults = {
    espSize = "2G";
    esp = {
      format = "vfat";
      mountpoint = "/boot";
      mountOptions = [ "umask=0077" ];
    };
    btrfsMountOptions = [ "compress=zstd:3" "nodiscard" "noatime" ];
    subvolumes = {
      "@" = "/";
      "@home" = "/home";
    };
  };
in
{
  inherit defaults;

  mkDisko = {
    device,
    mapperName,
    espSize ? defaults.espSize,
    esp ? defaults.esp,
    btrfsMountOptions ? defaults.btrfsMountOptions,
    subvolumes ? defaults.subvolumes,
  }:
  {
    disko.devices.disk.main = {
      type = "disk";
      inherit device;
      content = {
        type = "gpt";
        partitions = {
          ESP = {
            device = "${device}-part1";
            priority = 1;
            size = espSize;
            type = "EF00";
            content = esp // {
              type = "filesystem";
              extraArgs = [ "-F" "32" ];
            };
          };
          root = {
            device = "${device}-part2";
            size = "100%";
            content = {
              type = "luks";
              name = mapperName;
              extraFormatArgs = [ "--type" "luks2" ];
              content = {
                type = "btrfs";
                subvolumes = builtins.mapAttrs (_: mountpoint: {
                  inherit mountpoint;
                  mountOptions = btrfsMountOptions;
                }) subvolumes;
              };
            };
          };
        };
      };
    };
  };
}
