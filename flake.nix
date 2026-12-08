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
    sable = {
      url = "git+https://git.sable.moe/SableClient/sable-next?ref=refs/tags/v26.11.6&shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    uu-remote-linux = {
      url = "git+https://github.com/VallierDev/uu-remote-linux?ref=refs/tags/v0.2.72&shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    open-vetta = {
      url = "git+https://github.com/openvetta/open-vetta?ref=refs/tags/v0.6.45&shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    pyproject-nix = {
      url = "github:pyproject-nix/pyproject.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    uv2nix = {
      url = "github:pyproject-nix/uv2nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.pyproject-nix.follows = "pyproject-nix";
    };
    pyproject-build-systems = {
      url = "github:pyproject-nix/build-system-pkgs";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.pyproject-nix.follows = "pyproject-nix";
      inputs.uv2nix.follows = "uv2nix";
    };
  };

  outputs = { nixpkgs, desktop-nixpkgs, disko, lanzaboote, sable, uu-remote-linux, open-vetta, ... }@inputs:
    let
      inherit (nixpkgs) lib;
      forEachPkgs = f: lib.genAttrs [ "x86_64-linux" "aarch64-linux" ]
        (system: f nixpkgs.legacyPackages.${system});
      extraPackagesFor = pkgs: import ./packages { inherit pkgs desktop-nixpkgs sable open-vetta uu-remote-linux; };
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
        inherit (extraPackagesFor pkgs) cc-switch cider codex tabby-terminal;
        inherit (disko.packages.${pkgs.stdenv.hostPlatform.system}) disko;
        inherit (pkgs) sbctl;
      } // import ./packages/uv-tools {
        inherit pkgs;
        inherit (inputs) pyproject-nix uv2nix pyproject-build-systems;
      });
      devShells = forEachPkgs (pkgs: import ./devshells { inherit pkgs; });
      checks.x86_64-linux = import ./checks {
        pkgs = nixpkgs.legacyPackages.x86_64-linux;
        inherit lib mkHost nixosModules;
      };
    };
}
