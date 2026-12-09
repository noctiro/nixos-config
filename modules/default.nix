{ lib, extraPackagesFor, disko, lanzaboote, nixvim }:

let
  withExtraPackages = module: { pkgs, ... }: {
    imports = [ module ];
    _module.args.extraPackages = lib.mkDefault (extraPackagesFor pkgs);
  };
  editor = lib.modules.importApply ./common/editor.nix { inherit nixvim; };
  common = {
    imports = [ ./common editor ];
  };
in
{
  # Baselines
  inherit common;
  server = {
    imports = [ common ./server ];
  };
  personal = withExtraPackages {
    imports = [ common ./personal ];
  };

  # Opt-in per-host modules
  gaming = ./personal/gaming.nix;
  laptop = ./personal/laptop.nix;
  secureBoot = lib.modules.importApply ./personal/secure-boot.nix { inherit lanzaboote; };
  btrfsLuks = lib.modules.importApply ./personal/btrfs-luks.nix { inherit disko; };
}
