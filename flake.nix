{
  description = "NixOS configurations for personal desktops and servers";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    desktop-nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable-small";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hermes-agent.url = "git+https://github.com/NousResearch/hermes-agent?ref=refs/tags/v0.23.5&shallow=1";
    sable = {
      url = "git+https://git.sable.moe/SableClient/sable-next?ref=refs/tags/v26.11.5&shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    uu-remote-linux = {
      url = "git+https://github.com/VallierDev/uu-remote-linux?ref=refs/tags/v0.2.71&shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, desktop-nixpkgs, disko, lanzaboote, hermes-agent, sable, uu-remote-linux, ... }:
    let
      inherit (nixpkgs) lib;
      forEachPkgs = f: lib.genAttrs [ "x86_64-linux" "aarch64-linux" ]
        (system: f nixpkgs.legacyPackages.${system});
      extraPackagesFor = pkgs: import ./packages { inherit pkgs desktop-nixpkgs hermes-agent sable; };
      nixosModules = import ./nixos { inherit lib extraPackagesFor; };
      mkHost = import ./hosts/mk-host.nix {
        inherit lib;
        specialArgs = { inherit nixosModules disko lanzaboote uu-remote-linux; };
      };
    in
    {
      inherit nixosModules;
      nixosConfigurations = import ./hosts { inherit lib mkHost nixosModules; };

      packages = forEachPkgs (pkgs: {
        inherit (extraPackagesFor pkgs) cc-switch cider codex cua-driver hermes-agent tabby-terminal;
        inherit (disko.packages.${pkgs.stdenv.hostPlatform.system}) disko;
        inherit (pkgs) sbctl;
      });
      devShells = forEachPkgs (pkgs: import ./devshells { inherit pkgs; });
      checks.x86_64-linux = import ./checks {
        pkgs = nixpkgs.legacyPackages.x86_64-linux;
        inherit lib mkHost nixosModules;
      };
    };
}
