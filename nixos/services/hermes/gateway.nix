{ config, lib, pkgs, ... }:

let
  cfg = config.fleet.hermes;
  user = config.fleet.personal.user;
  gateway = config.fleet.apps.hermes-agent.package;
  common = pkgs.writeText "hermes-gateway.conf" (''
    [Service]
    # Hermes' unit pins HERMES_HOME, WorkingDirectory and HERMES_SUPERVISED_CHILD.
    ExecStart=
    ExecStart=${gateway}/bin/hermes gateway run
  '' + lib.optionalString (gateway ? hermesVenv) ''
    ExecStop=
    ExecStop=-${gateway.hermesVenv}/bin/python3 -I -m gateway.systemd_stop_mark
    ExecStopPost=
    ExecStopPost=-${gateway.hermesVenv}/bin/python3 -I -m gateway.cgroup_cleanup
  '' + lib.optionalString cfg.sandboxes.enable ''
    Environment="PATH=/run/current-system/sw/bin:/run/current-system/sw/sbin"
    ProtectHome=tmpfs
    BindPaths=-%h/.hermes
    ProtectSystem=strict
    PrivateTmp=yes
    PrivateDevices=yes
    NoNewPrivileges=yes
    UMask=0077
    InaccessiblePaths=-/nix/var/nix/daemon-socket -/run/dbus
    # The host CLI verifies the gateway's real PID and shares its adapter locks.
    ProtectProc=invisible
    StateDirectory=hermes/gateway-locks
    StateDirectoryMode=0700
  '' + lib.optionalString (cfg.sandboxes.enable && cfg.computerUse.enable) ''
    BindReadOnlyPaths=%h/.cache/cua-driver
  '');
  # systemd splits BindPaths at whitespace and colons, then expands specifiers.
  bindPath = path: lib.replaceStrings [ "%" "\t" "\n" "\r" ] [ "%%" "\\t" "\\n" "\\r" ]
    (lib.strings.escapeC [ " " ":" "\\" "\"" "'" ] path);
  unitDir = "etc/xdg/systemd/user";
  dropIns = pkgs.linkFarm "hermes-gateway-config" ({
    # A trailing dash is systemd's common drop-in prefix for the suffixed units.
    "${unitDir}/hermes-gateway.service.d/50-nixos-hermes.conf" = common;
    "${unitDir}/hermes-gateway-.service.d/50-nixos-hermes.conf" = common;
  } // lib.optionalAttrs cfg.sandboxes.enable (lib.mapAttrs' (unit: home:
    lib.nameValuePair "${unitDir}/${unit}.service.d/60-nixos-hermes-home.conf"
      (pkgs.writeText "hermes-profile-home.conf" ''
        [Service]
        BindPaths=${bindPath home}
      '')
  ) cfg.gateway.profileHomes));
in
{
  options.fleet.hermes.gateway.profileHomes = lib.mkOption {
    type = lib.types.addCheck (lib.types.attrsOf (lib.types.strMatching "/.+"))
      (homes: lib.all (unit: builtins.match "hermes-gateway(-[a-zA-Z0-9_][a-zA-Z0-9_.-]*)?" unit != null)
        (builtins.attrNames homes));
    default = { };
    example = { hermes-gateway-work = "/srv/hermes/profiles/work"; };
    description = ''
      Additional writable HERMES_HOME directories outside ~/.hermes for sandboxed gateways,
      keyed by their installed systemd unit name without .service. The CLI selects the profile.
    '';
  };

  config = lib.mkIf (config.fleet.apps.hermes-agent.enable && user != null
    && (cfg.sandboxes.enable || cfg.computerUse.enable)) {
    # Only the selected account's manager searches its per-user XDG config path.
    users.users.${user}.packages = [ dropIns ];
  };
}
