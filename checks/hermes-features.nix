{ pkgs, lib, personal, driverEnv }:

let
  gateway = (pkgs.writeShellScriptBin "hermes" "exit 0") // { hermesVenv = pkgs.emptyDirectory; };
  host = (lib.nixosSystem {
    modules = [ personal {
      nixpkgs.hostPlatform = pkgs.stdenv.hostPlatform.system;
      system.stateVersion = "26.05";
      fleet.personal.user = "desktop-user";
      # The gateway also needs Nix paths on machines without the desktop driver.
      fleet.apps.hermes-agent.package = gateway;
    } ];
  }).config;
in
assert !(host.systemd.user.services ? cua-driver);
assert !(host.environment.etc ? "hermes/config.yaml");
pkgs.runCommandLocal "hermes-features" {
  userEnv = host.environment.etc."profiles/per-user/desktop-user".source;
} ''
  units="$userEnv/etc/xdg/systemd/user"
  for unit in hermes-gateway hermes-gateway-; do
    conf="$units/$unit.service.d/50-nixos-hermes.conf"
    grep -Fxq 'ExecStart=${gateway}/bin/hermes gateway run' "$conf"
    grep -Fxq 'ExecStop=-${gateway.hermesVenv}/bin/python3 -I -m gateway.systemd_stop_mark' "$conf"
    grep -Fxq 'ExecStopPost=-${gateway.hermesVenv}/bin/python3 -I -m gateway.cgroup_cleanup' "$conf"
    grep -Eq '^Environment="PATH=.*:/run/current-system/sw/bin(:|")' "$conf"
  done

  source ${driverEnv}
  export CUA_DRIVER_RS_TELEMETRY_ENABLED=0
  checkPrivateSession() {
    if "$HERMES_CUA_DRIVER_CMD" mcp "$@" </dev/null 2>error; then exit 1; fi
    grep -Fq 'private service endpoint' error
  }
  checkPrivateSession --embedded
  CUA_DRIVER_EMBEDDED=1 checkPrivateSession
  touch "$out"
''
