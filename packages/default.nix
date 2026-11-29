{ pkgs, desktop-nixpkgs, hermes-agent }:

let
  system = pkgs.stdenv.hostPlatform.system;
  desktop = import desktop-nixpkgs {
    localSystem = system;
    config.allowUnfreePackages = [ "anytype" "anytype-heart" "cider-2" ];
  };
in
{
  inherit (desktop) anytype cc-switch codex tor-browser vesktop;
  cider = desktop.callPackage ./cider.nix { };
  hermes-agent = hermes-agent.packages.${system}.default;
  tabby-terminal = pkgs.callPackage ./tabby-terminal.nix { };
}
