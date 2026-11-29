{ pkgs, desktop-nixpkgs, hermes-agent, sable }:

let
  system = pkgs.stdenv.hostPlatform.system;
  desktop = import desktop-nixpkgs {
    localSystem = system;
    config.allowUnfreePackages = [ "anytype" "anytype-heart" "cider-2" ];
  };
  hermesPackages = hermes-agent.packages.${system};
  lock = pkgs.lib.importJSON ../flake.lock;
  lockedHermes = lock.nodes.${lock.nodes.${lock.root}.inputs.hermes-agent}.locked;
  hermesRelease = builtins.match "refs/tags/v([0-9]+[.][0-9]+[.][0-9]+)" (lockedHermes.ref or "");
in
{
  inherit (desktop) anytype cc-switch codex tor-browser vesktop;
  cider = desktop.callPackage ./cider.nix { };
  cua-driver = pkgs.callPackage ./cua-driver.nix {
    upstream = hermesPackages.pm-cua-driver;
  };
  # The upstream package needs the release version to build its install stamp.
  hermes-agent = hermesPackages.default.override (
    pkgs.lib.optionalAttrs (hermesRelease != null && (hermes-agent.rev or null) == lockedHermes.rev) {
      version = builtins.head hermesRelease;
    }
  );
  sable = sable.packages.${system}.sable-desktop;
  tabby-terminal = pkgs.callPackage ./tabby-terminal.nix { };
}
