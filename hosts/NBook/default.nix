{
  imports = [
    ../../profiles/personal
    ../../modules/laptop.nix
    ../../modules/gaming.nix
    ./graphics.nix
    ./performance.nix
    ./secure-boot.nix
    ./storage.nix
  ];

  system.stateVersion = "26.05";

  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;
  hardware.bluetooth.enable = true;
}
