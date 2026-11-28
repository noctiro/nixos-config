{ pkgs, desktop-nixpkgs, openfang }:

let
  system = pkgs.stdenv.hostPlatform.system;
  desktop = import desktop-nixpkgs {
    localSystem = system;
    config.allowUnfreePackages = [ "anytype" "anytype-heart" "cider-2" ];
  };
  exported = {
    inherit (desktop) cc-switch codex;
    cider = desktop.callPackage ./cider.nix { };
    openfang = openfang.packages.${system}.openfang-cli;
    tabby-terminal = pkgs.callPackage ./tabby-terminal.nix { };
  };
in
{
  inherit exported;
  appPackages = pkgs // exported // {
    inherit (desktop) anytype tor-browser vesktop;
  };
}
