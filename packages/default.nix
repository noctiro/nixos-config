{ pkgs, desktop-nixpkgs, hermes-agent }:

let
  system = pkgs.stdenv.hostPlatform.system;
  desktop = import desktop-nixpkgs {
    localSystem = system;
    config.allowUnfreePackages = [ "anytype" "anytype-heart" "cider-2" ];
  };
  lock = builtins.fromJSON (builtins.readFile ../flake.lock);
  lockedHermes = lock.nodes.${lock.nodes.${lock.root}.inputs.hermes-agent}.locked;
  hermesRelease = builtins.match "refs/tags/v([0-9]+[.][0-9]+[.][0-9]+)" (lockedHermes.ref or "");
in
{
  inherit (desktop) anytype cc-switch codex tor-browser vesktop;
  cider = desktop.callPackage ./cider.nix { };
  cua-driver = pkgs.callPackage ./cua-driver.nix {
    release = (pkgs.lib.importJSON (hermes-agent + "/pm/lock.json")).packages.cua-driver;
  };
  # The upstream package needs the release version to build its install stamp.
  hermes-agent = hermes-agent.packages.${system}.default.override (
    pkgs.lib.optionalAttrs (hermesRelease != null && (hermes-agent.rev or null) == lockedHermes.rev) {
      version = builtins.head hermesRelease;
    }
  );
  tabby-terminal = pkgs.callPackage ./tabby-terminal.nix { };
}
