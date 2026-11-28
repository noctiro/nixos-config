{ config, lib, pkgs, ... }:

let
  jdks = config.fleet.development.zuluPackages or [ ];
in
{
  imports = [ ./default.nix ];

  fleet.apps.prismlauncher.package = lib.mkDefault (
    if jdks == [ ] then pkgs.prismlauncher else pkgs.prismlauncher.override { inherit jdks; }
  );
}
