{ lib, pkgs, zuluPackages, ... }:

{
  fleet.apps.prismlauncher.package = lib.mkDefault (pkgs.prismlauncher.override {
    jdks = zuluPackages;
  });
}
