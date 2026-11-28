{ lib, lanzaboote, nixosModules }:

let
  siteFor = name: ./${name}/site.nix;
  configured = lib.filterAttrs (name: type:
    type == "directory" && builtins.pathExists (siteFor name)
  ) (builtins.readDir ./.);
in
lib.mapAttrs (name: _: lib.nixosSystem {
  specialArgs = { inherit lanzaboote nixosModules; };
  modules = [ { networking.hostName = lib.mkDefault name; } ./${name} (siteFor name) ];
}) configured
