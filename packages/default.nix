{ pkgs, desktop-nixpkgs, sable, open-vetta, uu-remote-linux }:

let
  system = pkgs.stdenv.hostPlatform.system;
  desktop = import desktop-nixpkgs {
    localSystem = system;
    config.allowUnfreePackages = [ "anytype" "anytype-heart" "cider-2" ];
  };
in
{
  inherit (desktop) cc-switch codex tor-browser vesktop;
  anytype = desktop.anytype.override {
    anytype-heart = desktop.anytype-heart.overrideAttrs (old: {
      # Go rejects embedded LLVM bitcode in cgo linker inputs.
      preBuild = old.preBuild + ''
        for archive in deps/libs/*/libtantivy_go.a; do
          chmod u+w "$archive"
          ${desktop.lib.getExe' desktop.buildPackages.binutils "objcopy"} \
            --remove-section=.llvmbc --remove-section=.llvmcmd "$archive"
        done
      '';
    });
  };
  cider = desktop.callPackage ./cider.nix { };
  sable = sable.packages.${system}.sable-desktop;
  tabby-terminal = pkgs.callPackage ./tabby-terminal.nix { };
  uu-remote-linux = uu-remote-linux.packages.${system}.default;
  vetta = open-vetta.packages.${system}.vetta or null;
}
