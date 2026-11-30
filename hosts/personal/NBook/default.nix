{ pkgs, nixosModules, disko, lanzaboote, uu-remote-linux, ... }:

let
  uuRemote = uu-remote-linux.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  imports = [
    ../noctiro.nix
    nixosModules.laptop
    nixosModules.gaming
    disko.nixosModules.disko
    lanzaboote.nixosModules.lanzaboote
    ./graphics.nix
    nixosModules.workstationPerformance
    ./performance.nix
    ./secure-boot.nix
    ./storage.nix
  ];

  system.stateVersion = "26.05";

  fleet.hermes.computerUse.enable = true;
  fleet.apps.uu-remote-linux.package = uuRemote;
  # Install the user unit for the desktop launcher to start on demand.
  systemd.packages = [ uuRemote ];

  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;
  hardware.bluetooth.enable = true;
}
