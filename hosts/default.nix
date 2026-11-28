{ lib, mkHost, nixosModules }:

let
  hostsIn = group: role:
    let
      configured = lib.filterAttrs (name: type:
        type == "directory" && builtins.pathExists (group + "/${name}/site.nix")
      ) (builtins.readDir group);
    in
    lib.mapAttrs (name: _: mkHost {
      inherit role;
      directory = group + "/${name}";
    }) configured;
in
lib.attrsets.unionOfDisjoint
  (hostsIn ./personal nixosModules.personal)
  (hostsIn ./servers nixosModules.server)
