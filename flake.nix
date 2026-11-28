{
  description = "NixOS configurations for personal desktops and servers";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    desktop-nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable-small";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    openfang.url = "github:RightNow-AI/openfang/v0.6.9";
  };

  outputs = { nixpkgs, desktop-nixpkgs, home-manager, lanzaboote, openfang, ... }:
    let
      inherit (nixpkgs) lib;
      forEachPkgs = f: lib.genAttrs [ "x86_64-linux" "aarch64-linux" ]
        (system: f nixpkgs.legacyPackages.${system});
      packagesFor = pkgs: import ./packages { inherit pkgs desktop-nixpkgs openfang; };
      nixosModules = {
        base = ./profiles/base.nix;
        server = ./profiles/server.nix;
        personal = { pkgs, ... }: {
          imports = [ home-manager.nixosModules.home-manager ./profiles/personal ];
          _module.args.appPackages = (packagesFor pkgs).appPackages;
        };
        laptop = ./modules/laptop.nix;
        desktop = ./modules/desktop;
        development = ./modules/development;
        gaming = ./modules/gaming.nix;
      };
    in
    {
      inherit nixosModules;

      nixosConfigurations = import ./hosts { inherit lib lanzaboote nixosModules; };

      packages = forEachPkgs (pkgs: (packagesFor pkgs).exported);
      checks.x86_64-linux.server-security =
        nixpkgs.legacyPackages.x86_64-linux.testers.runNixOSTest ./checks/server-security.nix;
      devShells = forEachPkgs (pkgs: import ./modules/development/shells.nix { inherit pkgs; });
    };
}
