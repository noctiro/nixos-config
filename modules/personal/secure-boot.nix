{ lanzaboote }:
{ lib, pkgs, ... }:

{
  imports = [ lanzaboote.nixosModules.lanzaboote ];

  boot.loader.timeout = lib.mkDefault 5;
  boot.loader.systemd-boot.enable = lib.mkForce false;
  boot.loader.efi = {
    efiSysMountPoint = lib.mkDefault "/boot";
    canTouchEfiVariables = lib.mkDefault false;
  };

  # Keep the signing material outside the flake and Nix store.
  boot.lanzaboote = {
    enable = lib.mkDefault true;
    configurationLimit = lib.mkDefault 4;
    pkiBundle = lib.mkDefault "/var/lib/sbctl";
  };

  environment.systemPackages = [ pkgs.sbctl ];
}
