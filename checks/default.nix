{ pkgs, lib, mkHost, nixosModules, uu-remote-linux }:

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
    builtins.seq nbook.config.system.build.toplevel.drvPath
    (pkgs.runCommandLocal "nbook-eval" { } ''touch "$out"'');
  personal-role = import ./personal-role.nix { inherit pkgs lib uu-remote-linux; inherit (nixosModules) personal desktop; };
  server-security = pkgs.testers.runNixOSTest {
    imports = [ ./server-security.nix ];
    nodes.server.imports = [ nixosModules.server ];
  };
}
