{
  description = "NixOS configurations for personal desktops and servers";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    desktop-nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable-small";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    openfang.url = "github:RightNow-AI/openfang/v0.6.9";
  };

  outputs = { nixpkgs, desktop-nixpkgs, disko, lanzaboote, openfang, ... }:
    let
      inherit (nixpkgs) lib;
      forEachPkgs = f: lib.genAttrs [ "x86_64-linux" "aarch64-linux" ]
        (system: f nixpkgs.legacyPackages.${system});
      extraPackagesFor = pkgs: import ./packages { inherit pkgs desktop-nixpkgs openfang; };
      nixosModules = import ./nixos { inherit lib extraPackagesFor; };
      mkHost = import ./hosts/mk-host.nix {
        inherit lib;
        specialArgs = { inherit nixosModules disko lanzaboote; };
      };
    in
    {
      inherit nixosModules;
      nixosConfigurations = import ./hosts { inherit lib mkHost nixosModules; };

      packages = forEachPkgs (pkgs: {
        inherit (extraPackagesFor pkgs) cc-switch cider codex openfang tabby-terminal;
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
