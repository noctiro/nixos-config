{ lib, extraPackagesFor, disko, lanzaboote }:

let
  withExtraPackages = module: { pkgs, ... }: {
    imports = [ module ];
    _module.args.extraPackages = lib.mkDefault (extraPackagesFor pkgs);
  };
in
{
  # Baselines
  common = ./common;
  server = ./server;
  personal = withExtraPackages ./personal;

  # Opt-in per-host modules
  gaming = ./personal/gaming.nix;
  laptop = ./personal/laptop.nix;
  secureBoot = lib.modules.importApply ./personal/secure-boot.nix { inherit lanzaboote; };
  btrfsLuks = lib.modules.importApply ./personal/btrfs-luks.nix { inherit disko; };
}
