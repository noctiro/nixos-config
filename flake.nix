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
      packagesFor = pkgs: import ./packages { inherit pkgs desktop-nixpkgs openfang; };
      appPackagesModule = { pkgs, ... }: {
        _module.args.appPackages = (packagesFor pkgs).appPackages;
      };
      nixosModules = {
        base = ./profiles/base.nix;
        server = ./profiles/server.nix;
        personal = {
          imports = [ ./profiles/personal appPackagesModule ];
        };
        laptop = ./modules/laptop.nix;
        desktop = {
          imports = [ ./modules/desktop ./modules/apps/kitty ];
        };
        development = ./modules/development;
        gaming = ./modules/gaming.nix;
      };
    in
    {
      inherit nixosModules;

      nixosConfigurations = import ./hosts { inherit lib disko lanzaboote appPackagesModule; };

      packages = forEachPkgs (pkgs: (packagesFor pkgs).exported // {
        inherit (disko.packages.${pkgs.stdenv.hostPlatform.system}) disko;
        inherit (pkgs) sbctl;
      });
      checks.x86_64-linux.server-security =
        nixpkgs.legacyPackages.x86_64-linux.testers.runNixOSTest ./checks/server-security.nix;
      devShells = forEachPkgs (pkgs: import ./modules/development/shells.nix { inherit pkgs; });
    };
}
