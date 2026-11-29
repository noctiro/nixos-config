{ pkgs, lib, personal }:

let
  host = lib.nixosSystem {
    modules = [ personal {
      nixpkgs.hostPlatform = pkgs.stdenv.hostPlatform.system;
      system.stateVersion = "26.05";
      fleet.personal.user = "desktop-user";
      # Inspect the generated unit files without building the full agent.
      fleet.apps.hermes-agent.package = (pkgs.writeShellScriptBin "hermes" "exit 0") // {
        hermesVenv = pkgs.emptyDirectory;
      };
    } ];
  };
  desktop = (host.extendModules {
    modules = [ { fleet.hermes.computerUse.enable = true; } ];
  }).config;
  sandbox = (host.extendModules {
    modules = [ {
      fleet.hermes.sandboxes.enable = true;
      fleet.hermes.gateway.profileHomes.hermes-gateway-review = "/srv/hermes/review";
    } ];
  }).config;
  profileManaged = (host.extendModules {
    modules = [ {
      fleet.hermes.computerUse.enable = true;
      fleet.hermes.settings.platform_toolsets = lib.mkForce { };
    } ];
  }).config;
  platforms = [ "cli" "telegram" "weixin" "api_server" "acp" "cron" ];
  desktopPolicy = desktop.fleet.hermes.settings;
  sandboxPolicy = sandbox.fleet.hermes.settings;
in
assert desktop.systemd.user.services ? cua-driver;
assert desktop.environment.etc ? "hermes/.env";
assert !(desktop.systemd.sockets ? hermes-sandboxes);
assert !(desktopPolicy.mcp_servers or { } ? microsandbox);
assert lib.all (p: lib.elem "computer_use" desktopPolicy.platform_toolsets.${p}) platforms;
assert !(lib.elem "terminal" (desktopPolicy.agent.disabled_toolsets or [ ]));
assert profileManaged.fleet.hermes.settings.platform_toolsets == { };
assert sandbox.systemd.sockets ? hermes-sandboxes;
assert sandboxPolicy.mcp_servers ? microsandbox;
assert !(sandbox.systemd.user.services ? cua-driver);
assert !(sandbox.environment.etc ? "hermes/.env");
assert lib.elem "terminal" sandboxPolicy.agent.disabled_toolsets;
assert lib.elem "computer_use" sandboxPolicy.agent.disabled_toolsets;
assert lib.all (p:
  let tools = sandboxPolicy.platform_toolsets.${p};
  in lib.elem "microsandbox" tools && !(lib.elem "computer_use" tools)) platforms;
assert lib.elem "hermes-weixin" sandboxPolicy.platform_toolsets.weixin;
pkgs.runCommandLocal "hermes-features" {
  desktopUserEnv = desktop.environment.etc."profiles/per-user/desktop-user".source;
  vmUserEnv = sandbox.environment.etc."profiles/per-user/desktop-user".source;
} ''
  for profile in "$desktopUserEnv" "$vmUserEnv"; do
    units="$profile/etc/xdg/systemd/user"
    grep -Fq '/bin/hermes gateway run' "$units/hermes-gateway.service.d/"*.conf
    grep -Fq '/bin/hermes gateway run' "$units/hermes-gateway-.service.d/"*.conf
  done
  if grep -Fq 'ProtectHome=tmpfs' "$desktopUserEnv"/etc/xdg/systemd/user/hermes-gateway.service.d/*.conf; then
    exit 1
  fi
  grep -Fq 'ProtectHome=tmpfs' "$vmUserEnv"/etc/xdg/systemd/user/hermes-gateway.service.d/*.conf
  grep -Fq '/srv/hermes/review' "$vmUserEnv"/etc/xdg/systemd/user/hermes-gateway-review.service.d/*.conf
  if grep -Fq '/srv/hermes/review' "$vmUserEnv"/etc/xdg/systemd/user/hermes-gateway{,-}.service.d/*.conf; then
    exit 1
  fi
  touch "$out"
''
