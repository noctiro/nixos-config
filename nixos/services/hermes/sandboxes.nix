{ config, lib, pkgs, ... }:

let
  user = config.fleet.personal.user;
  work = "/var/lib/hermes-work";
  sandboxAccount = "hermes-sandboxes";
  sandboxState = "/var/lib/${sandboxAccount}";
  sandboxSocket = "/run/${sandboxAccount}.sock";
  msb = pkgs.callPackage ../../../packages/microsandbox.nix { };
  sandboxMcp = pkgs.callPackage ../../../packages/microsandbox-mcp { microsandbox = msb; };
  image = pkgs.callPackage ../../../packages/hermes-sandbox-image.nix { };
in
{
  options.fleet.hermes.sandboxes.enable = lib.mkEnableOption
    "offline Microsandbox VMs for the personal Hermes account";

  config = lib.mkIf (config.fleet.hermes.sandboxes.enable && user != null && config.fleet.apps.hermes-agent.enable) {
    assertions = [ {
      assertion = pkgs.stdenv.hostPlatform.system == "x86_64-linux";
      message = "Hermes sandboxes require x86_64-linux for the pinned Microsandbox MCP and guest image.";
    } ];

    environment.systemPackages = [ msb ];
    fleet.hermes.settings.mcp_servers.microsandbox = {
      command = "${pkgs.libressl.nc}/bin/nc";
      args = [ "-N" "-U" sandboxSocket ];
      connect_timeout = 60;
      tools.include = [
        "image_list" "sandbox_run" "sandbox_create" "sandbox_list" "sandbox_status"
        "sandbox_start" "sandbox_stop" "sandbox_remove" "sandbox_shell"
        "sandbox_fs_list" "sandbox_fs_read" "sandbox_fs_write"
        "sandbox_fs_copy" "sandbox_fs_copy_from_host" "sandbox_fs_copy_to_host"
        "sandbox_logs_read" "sandbox_metrics"
      ];
    };

    users.groups.${sandboxAccount} = { };
    users.users.${sandboxAccount} = {
      isSystemUser = true;
      group = sandboxAccount;
      home = sandboxState;
    };
    systemd.tmpfiles.rules = [ "d ${work} 2770 ${sandboxAccount} ${config.users.users.${user}.group} -" ];

    systemd.sockets.hermes-sandboxes = {
      description = "Hermes Microsandbox management socket";
      wantedBy = [ "sockets.target" ];
      socketConfig = {
        ListenStream = sandboxSocket;
        SocketUser = user;
        SocketMode = "0600";
        RemoveOnStop = true;
      };
    };
    systemd.services.hermes-sandboxes = {
      description = "Microsandbox manager for Hermes task VMs";
      requires = [ "hermes-sandboxes.socket" ];
      after = [ "hermes-sandboxes.socket" ];
      environment = {
        HOME = sandboxState;
        MSB_HOME = "${sandboxState}/msb";
        MSB_BACKEND = "local";
        MICROSANDBOX_MCP_HOST_PATHS = work;
      };
      path = [ msb ];
      serviceConfig = {
        User = sandboxAccount;
        Group = sandboxAccount;
        SupplementaryGroups = [ "kvm" config.users.users.${user}.group ];
        StateDirectory = sandboxAccount;
        StateDirectoryMode = "0700";
        WorkingDirectory = sandboxState;
        ReadWritePaths = [ work ];
        UMask = "0007";
        ProtectHome = true;
        ProtectSystem = "strict";
        PrivateTmp = true;
        NoNewPrivileges = true;
        InaccessiblePaths = [ "-/nix/var/nix/daemon-socket" "-/run/dbus" ];
        PrivateNetwork = true;
        DevicePolicy = "closed";
        DeviceAllow = [ "/dev/kvm rw" ];
        RestrictAddressFamilies = [ "AF_UNIX" "AF_NETLINK" "AF_VSOCK" ];
        ExecStartPre = "${msb}/bin/msb image load --input ${image} --tag ${image.imageName}:${image.imageTag}";
        # A long-lived listener owns the cgroup so a client's exit leaves its VMs running.
        ExecStart = lib.concatStringsSep " " [
          "${pkgs.systemd}/bin/systemd-socket-activate --accept --inetd"
          "-E HOME -E MSB_HOME -E MSB_BACKEND -E MICROSANDBOX_MCP_HOST_PATHS"
          "${sandboxMcp}/bin/microsandbox-mcp"
        ];
      };
    };
  };
}
