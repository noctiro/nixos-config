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
    assert nbook.config.environment.etc ? "hermes/config.yaml";
    assert nbook.config.environment.etc ? "hermes/.env";
    assert nbook.config.fleet.hermes.settings == { computer_use.native_wayland = true; };
    assert nbook.config.systemd.user.services.cua-driver.unitConfig.ConditionUser == nbook.config.fleet.personal.user;
    builtins.seq nbook.config.system.build.toplevel.drvPath
    (pkgs.runCommandLocal "nbook-eval" { } ''touch "$out"'');
  personal-role = import ./personal-role.nix { inherit pkgs lib; inherit (nixosModules) personal desktop; };
  hermes-features = import ./hermes-features.nix {
    inherit pkgs lib;
    inherit (nixosModules) personal;
    driverEnv = nbook.config.environment.etc."hermes/.env".source;
  };
  server-security = pkgs.testers.runNixOSTest {
    imports = [ ./server-security.nix ];
    nodes.server.imports = [ nixosModules.server ];
  };
}
