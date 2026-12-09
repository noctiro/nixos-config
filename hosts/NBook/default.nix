{ config, nixosModules, ... }:

{
  imports = [
    nixosModules.personal
    ../noctiro.nix
    nixosModules.btrfsLuks
    nixosModules.gaming
    nixosModules.laptop
    nixosModules.secureBoot
  ];

  system.stateVersion = "26.05";

  # Keep in sync with ./disko.nix.
  fleet.storage.btrfsLuks.mapperName = "nbook-root";

  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;
  hardware.bluetooth.enable = true;

  # Keep the internal-panel PSR workaround (0x10) and enable active AMD P-State.
  boot.kernelParams = [ "amdgpu.dcdebugmask=0x10" "amd_pstate=active" ];

  nixpkgs.config.allowUnfreePackages = [ "nvidia-x11" "nvidia-settings" ];
  # NixOS also uses this driver selection for Wayland and PRIME offload.
  services.xserver.videoDrivers = [ "nvidia" ];
  services.switcherooControl.enable = true;
  services.udev.packages = [ config.services.switcherooControl.package ];
  hardware.nvidia = {
    open = true;
    modesetting.enable = true;
    prime = {
      amdgpuBusId = "PCI:5:0:0";
      nvidiaBusId = "PCI:1:0:0";
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
    };
  };

  # Leave room for the interactive desktop during local package builds.
  nix.settings = {
    max-jobs = 2;
    cores = 6;
  };
  hardware.block.scheduler."nvme[0-9]*" = "kyber";
}
