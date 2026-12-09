{ disko }:
{ config, lib, ... }:

let
  cfg = config.fleet.storage.btrfsLuks;
  inherit (import ../../lib/btrfs-luks.nix) defaults;
  inherit (lib) mkOption types;
in
{
  imports = [ disko.nixosModules.disko ];

  options.fleet.storage.btrfsLuks = {
    mapperName = mkOption {
      type = types.nonEmptyStr;
      description = "LUKS mapper name for the encrypted root device.";
    };
    allowDiscards = mkOption {
      type = types.bool;
      default = true;
      description = "Allow TRIM/discard pass-through to the underlying LUKS device.";
    };
    btrfsMountOptions = mkOption {
      type = types.listOf types.str;
      default = defaults.btrfsMountOptions;
      description = "Mount options applied to Btrfs subvolumes.";
    };
    subvolumes = mkOption {
      type = types.attrsOf types.str;
      default = defaults.subvolumes;
      description = "Mapping of Btrfs subvolume names to mountpoints.";
    };
    esp = {
      format = mkOption {
        type = types.str;
        default = defaults.esp.format;
        description = "Filesystem type for the EFI System Partition.";
      };
      mountpoint = mkOption {
        type = types.str;
        default = defaults.esp.mountpoint;
        description = "Mountpoint for the EFI System Partition.";
      };
      mountOptions = mkOption {
        type = types.listOf types.str;
        default = defaults.esp.mountOptions;
        description = "Mount options for the EFI System Partition.";
      };
    };
    fstrimInterval = mkOption {
      type = types.str;
      default = "weekly";
      description = "Systemd calendar interval for periodic fstrim.";
    };
  };

  config = {
    boot.initrd.luks.devices.${cfg.mapperName} = {
      allowDiscards = lib.mkDefault cfg.allowDiscards;
      # Detach the encrypted device after the root filesystem is unmounted.
      crypttabExtraOpts = [ "x-initrd.attach" ];
    };

    services.fstrim = {
      enable = true;
      interval = lib.mkDefault cfg.fstrimInterval;
    };

    fileSystems = lib.mkIf (config.disko.devices.disk == { }) (
      lib.mapAttrs' (subvolume: mountpoint: lib.nameValuePair mountpoint {
        device = "/dev/mapper/${cfg.mapperName}";
        fsType = "btrfs";
        options = [ "subvol=${subvolume}" ] ++ cfg.btrfsMountOptions;
      }) cfg.subvolumes // {
        ${cfg.esp.mountpoint} = {
          fsType = cfg.esp.format;
          options = cfg.esp.mountOptions;
        };
      }
    );
  };
}
