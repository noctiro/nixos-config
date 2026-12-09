{ pkgs, lib, mkHost, nixosModules }:

let
  nbookDir = ../hosts/NBook;
  nbook = mkHost {
    directory = nbookDir;
    site = {
      imports = [ (import (nbookDir + "/disko.nix") { device = "/dev/disk/by-id/nvme-eval"; }) ];
      nixpkgs.hostPlatform = pkgs.stdenv.hostPlatform.system;
    };
  };
  server = lib.nixosSystem {
    modules = [
      nixosModules.server
      {
        nixpkgs.hostPlatform = pkgs.stdenv.hostPlatform.system;
        system.stateVersion = "26.05";
        fileSystems."/" = {
          device = "/dev/null";
          fsType = "ext4";
        };
        boot.loader.grub.device = "nodev";
      }
    ];
  };
  evalCheck = name: config:
    builtins.seq config.config.system.build.toplevel.drvPath
    (pkgs.runCommandLocal name { } ''touch "$out"'');
in
{
  # Resolve the whole system at evaluation time. Each check builds only a marker.
  nbook-eval = evalCheck "nbook-eval" nbook;
  server-eval = evalCheck "server-eval" server;
}
