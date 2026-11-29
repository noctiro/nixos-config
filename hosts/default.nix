{ lib, mkHost, nixosModules }:

let
  hostsIn = group: role:
    let
      installed = /etc/nixos/hosts + "/${baseNameOf group}";
      from = sites: lib.mapAttrs (name: _: mkHost {
        inherit role;
        directory = group + "/${name}";
        site = sites + "/${name}/site.nix";
      }) (lib.filterAttrs (name: type:
        type == "directory" && builtins.pathExists (sites + "/${name}/site.nix")
      ) (builtins.readDir sites));
    in
    # With --impure, also load installed sites. The installer's generated site takes precedence.
    lib.optionalAttrs (builtins.pathExists installed) (from installed) // from group;
in
lib.attrsets.unionOfDisjoint
  (hostsIn ./personal nixosModules.personal)
  (hostsIn ./servers nixosModules.server)
