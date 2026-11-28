{ config, lib, disko, ... }:

let
  inherit (import ./storage-layout.nix) mapperName btrfsMountOptions subvolumes esp;
in
{
  imports = [ disko.nixosModules.disko ];

  boot.initrd = {
    systemd.enable = true;
    luks.devices.${mapperName} = {
      allowDiscards = lib.mkDefault true;
      # Detach the encrypted device after the root filesystem is unmounted.
      crypttabExtraOpts = [ "x-initrd.attach" ];
    };
  };

  services.fstrim = {
    enable = true;
    interval = "weekly";
  };

  fileSystems = lib.mkIf (config.disko.devices.disk == { }) (
    lib.mapAttrs' (subvolume: mountpoint: lib.nameValuePair mountpoint {
      device = "/dev/mapper/${mapperName}";
      fsType = "btrfs";
      options = [ "subvol=${subvolume}" ] ++ btrfsMountOptions;
    }) subvolumes // {
      ${esp.mountpoint} = {
        fsType = esp.format;
        options = esp.mountOptions;
      };
    }
  );
}
