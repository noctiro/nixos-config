{ device, ... }:

let
  inherit (import ./storage-layout.nix) mapperName btrfsMountOptions subvolumes esp;
in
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
          size = "2G";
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
}
