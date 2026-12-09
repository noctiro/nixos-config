{ lib, nixosModules }:

let
  mkHost = { directory, role ? null, site ? directory + "/site.nix" }:
    let
      hasDefault = builtins.pathExists (directory + "/default.nix");
    in
    lib.nixosSystem {
      specialArgs = { inherit nixosModules; };
      modules = [
        { networking.hostName = lib.mkDefault (baseNameOf directory); }
      ]
      ++ lib.optional (role != null) role
      ++ lib.optional hasDefault directory
      ++ [ site ];
    };

  from = sites: lib.mapAttrs (name: _: mkHost {
    directory = ./. + "/${name}";
    site = sites + "/${name}/site.nix";
  }) (lib.filterAttrs (name: type:
    type == "directory" && builtins.pathExists (sites + "/${name}/site.nix")
  ) (builtins.readDir sites));

  installed = /etc/nixos/hosts;
in
{
  inherit mkHost;
  # With --impure, also load installed sites. The installer's generated site takes precedence.
  configurations = lib.optionalAttrs (builtins.pathExists installed) (from installed) // from ./.;
}
