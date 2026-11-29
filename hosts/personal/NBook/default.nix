{ nixosModules, disko, lanzaboote, ... }:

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
  fleet.hermes.sandboxes.enable = true;

  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;
  hardware.bluetooth.enable = true;
}
