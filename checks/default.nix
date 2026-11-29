{ pkgs, lib, mkHost, nixosModules }:

let
  nbookDir = ../hosts/personal/NBook;
  nbook = mkHost {
    directory = nbookDir;
    role = nixosModules.personal;
    site = {
      imports = [ (import (nbookDir + "/disko.nix") { device = "/dev/disk/by-id/nvme-eval"; }) ];
      nixpkgs.hostPlatform = pkgs.stdenv.hostPlatform.system;
    };
  };
in
{
  # Resolve the whole system at evaluation time. The check builds only a marker.
  nbook-eval =
    assert nbook.config.systemd.sockets.hermes-sandboxes.socketConfig.SocketUser == nbook.config.fleet.personal.user;
    assert nbook.config.environment.etc ? "hermes/config.yaml";
    assert lib.all (platform:
      let tools = nbook.config.fleet.hermes.settings.platform_toolsets.${platform};
      in lib.elem "computer_use" tools && lib.elem "microsandbox" tools)
      [ "cli" "telegram" "weixin" "api_server" "acp" "cron" ];
    assert !(lib.elem "computer_use" nbook.config.fleet.hermes.settings.agent.disabled_toolsets);
    assert nbook.config.systemd.user.services.cua-driver.unitConfig.ConditionUser == nbook.config.fleet.personal.user;
    builtins.seq nbook.config.system.build.toplevel.drvPath
    (pkgs.runCommandLocal "nbook-eval" { } ''touch "$out"'');
  personal-role = import ./personal-role.nix { inherit pkgs lib; inherit (nixosModules) personal desktop; };
  hermes-features = import ./hermes-features.nix { inherit pkgs lib; inherit (nixosModules) personal; };
  server-security = pkgs.testers.runNixOSTest {
    imports = [ ./server-security.nix ];
    nodes.server.imports = [ nixosModules.server ];
  };
}
