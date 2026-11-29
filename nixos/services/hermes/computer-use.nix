{ config, lib, pkgs, ... }:

let
  cfg = config.fleet.hermes.computerUse;
  user = config.fleet.personal.user;
  driver = lib.getExe cfg.package;
  # Linux runs bare "mcp" inside the caller. Route the standard Hermes
  # session to the graphical daemon, and preserve explicit private sessions.
  hermesDriver = pkgs.writeShellScript "hermes-cua-driver" ''
    set -eo pipefail
    case "$1" in
      manifest)
        ${driver} "$@" | ${lib.getExe pkgs.jq} --arg cmd "$0" '.mcp_invocation.command = $cmd'
        exit ;;
      mcp)
        for arg in "$@"; do
          case "$arg" in --socket|--socket=*|--direct) exec ${driver} "$@" ;; esac
        done
        exec ${driver} "$@" --socket "$HOME/.cache/cua-driver/cua-driver.sock" ;;
    esac
    exec ${driver} "$@"
  '';
in
{
  options.fleet.hermes.computerUse = {
    enable = lib.mkEnableOption "Hermes control of the logged-in user's desktop through cua-driver";
    package = lib.mkOption {
      type = lib.types.package;
      description = "Desktop driver compatible with the installed Hermes version.";
    };
  };

  config = lib.mkIf (cfg.enable && user != null && config.fleet.apps.hermes-agent.enable) {
    environment.systemPackages = [ cfg.package ];
    # Hermes checks its own package manager unless an external driver is selected.
    environment.etc."hermes/.env".text = "HERMES_CUA_DRIVER_CMD=${hermesDriver}\n";
    fleet.hermes.settings = {
      computer_use.backend = "cua";
      computer_use.native_wayland = true;
      bot_desktop.placement = "gateway";
    };

    # Create the socket directory before a lingering gateway enters its mount namespace.
    systemd.user.tmpfiles.users.${user}.rules = [ "d %h/.cache/cua-driver 0700 - - -" ];
    systemd.user.services.cua-driver = {
      description = "Computer Use for the active desktop session";
      wantedBy = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      after = [ "graphical-session-pre.target" ];
      unitConfig.ConditionUser = user;
      environment = {
        CUA_DRIVER_RS_ENABLE_WAYLAND = "1";
        CUA_DRIVER_RS_TELEMETRY_ENABLED = "0";
      };
      serviceConfig = {
        ExecStart = "${driver} serve";
        Restart = "on-failure";
        UMask = "0077";
      };
    };
  };
}
