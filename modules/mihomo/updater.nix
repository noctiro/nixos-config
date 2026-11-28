{ config, lib, pkgs, utils, ... }:

let
  cfg = config.services.mihomo;
  configDir = dirOf cfg.configFile;
  subscriptionDir = "/etc/mihomo-updater";
  subscriptionFile = "${subscriptionDir}/subscription.url";
  updater = pkgs.writeShellApplication {
    name = "mihomo-config-update";
    inheritPath = false;
    runtimeInputs = with pkgs; [ coreutils curl diffutils systemd util-linux ];
    runtimeEnv = {
      MIHOMO_BIN = lib.getExe cfg.package;
      MIHOMO_CONFIG_FILE = cfg.configFile;
      MIHOMO_STATE_DIR = "/var/lib/private/mihomo";
      MIHOMO_SUBSCRIPTION_FILE = subscriptionFile;
    };
    text = builtins.readFile ./update.sh;
  };

  updateService = { description, args ? [ ] }: {
    inherit description;
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    unitConfig.ConditionPathExists = subscriptionFile;
    serviceConfig = {
      Type = "oneshot";
      ExecStart = utils.escapeSystemdExecArgs ([ (lib.getExe updater) ] ++ args);
      UMask = "0077";
      TimeoutStartSec = "5min";

      RuntimeDirectory = "mihomo-config-update";
      RuntimeDirectoryMode = "0700";
      RuntimeDirectoryPreserve = "yes";
      ReadWritePaths = [ configDir ];

      # Reading the dynamic user's state for validation needs this capability.
      CapabilityBoundingSet = [ "CAP_DAC_READ_SEARCH" ];
      NoNewPrivileges = true;
      PrivateDevices = true;
      PrivateTmp = true;
      ProtectSystem = "strict";
      ProtectHome = true;
      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectKernelLogs = true;
      ProtectControlGroups = true;
      ProtectClock = true;
      RestrictSUIDSGID = true;
      RestrictRealtime = true;
      LockPersonality = true;
      RestrictAddressFamilies = [ "AF_UNIX" "AF_INET" "AF_INET6" "AF_NETLINK" ];
    };
  };
in
{
  config = lib.mkIf cfg.enable {
    systemd.tmpfiles.settings."20-mihomo" = {
      ${subscriptionDir}.d.mode = "0700";
    } // lib.optionalAttrs (configDir == "/etc/mihomo") {
      # A host override may point into an existing shared directory such as /etc.
      "/etc/mihomo".d.mode = "0700";
    };

    systemd.services = {
      mihomo-config-update = updateService {
        description = "Download, validate and activate the Mihomo subscription";
      };
      mihomo-config-update-force = updateService {
        description = "Download the Mihomo subscription and force activation";
        args = [ "--force" ];
      };
    };

    systemd.timers.mihomo-config-update = {
      description = "Update the Mihomo subscription every six hours";
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = lib.mkDefault "*-*-* 00/6:00:00";
        RandomizedDelaySec = "10min";
        AccuracySec = "1min";
        Persistent = true;
      };
    };
  };
}
