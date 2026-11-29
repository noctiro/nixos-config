{ config, lib, pkgs, ... }:

let
  user = config.fleet.personal.user;
  gateway = config.fleet.apps.hermes-agent.package;
  common = pkgs.writeText "hermes-gateway.conf" (''
    [Service]
    # Hermes' unit pins HERMES_HOME, WorkingDirectory and HERMES_SUPERVISED_CHILD.
    ExecStart=
    ExecStart=${gateway}/bin/hermes gateway run
    # The generated user unit sets a conventional Linux PATH. Host tools live in Nix profiles.
    Environment="PATH=/run/wrappers/bin:%h/.nix-profile/bin:%S/nix/profile/bin:/etc/profiles/per-user/%u/bin:/nix/var/nix/profiles/default/bin:/run/current-system/sw/bin:%h/.local/bin"
  '' + lib.optionalString (gateway ? hermesVenv) ''
    ExecStop=
    ExecStop=-${gateway.hermesVenv}/bin/python3 -I -m gateway.systemd_stop_mark
    ExecStopPost=
    ExecStopPost=-${gateway.hermesVenv}/bin/python3 -I -m gateway.cgroup_cleanup
  '');
  unitDir = "etc/xdg/systemd/user";
  dropIns = pkgs.linkFarm "hermes-gateway-config" {
    # A trailing dash is systemd's common drop-in prefix for the suffixed units.
    "${unitDir}/hermes-gateway.service.d/50-nixos-hermes.conf" = common;
    "${unitDir}/hermes-gateway-.service.d/50-nixos-hermes.conf" = common;
  };
in
{
  config = lib.mkIf (config.fleet.apps.hermes-agent.enable && user != null) {
    # Only the selected account's manager searches its per-user XDG config path.
    users.users.${user}.packages = [ dropIns ];
  };
}
