{ lanzaboote, pkgs, ... }:

{
  imports = [ lanzaboote.nixosModules.lanzaboote ];

  boot.loader.timeout = 5;
  boot.loader.systemd-boot.enable = false;
  boot.loader.efi = {
    efiSysMountPoint = "/boot";
    canTouchEfiVariables = false;
  };

  # Keep the signing material outside the flake and Nix store.
  boot.lanzaboote = {
    enable = true;
    configurationLimit = 4;
    pkiBundle = "/var/lib/sbctl";
  };

  environment.systemPackages = [ pkgs.sbctl ];
}
