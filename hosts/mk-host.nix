{ lib, specialArgs }:

{ directory, role, site ? directory + "/site.nix" }:
lib.nixosSystem {
  inherit specialArgs;
  modules = [
    { networking.hostName = lib.mkDefault (baseNameOf directory); }
    role
  ] ++ lib.optional (builtins.pathExists (directory + "/default.nix")) directory ++ [ site ];
}
