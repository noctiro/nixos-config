{ config, ... }:

{
  # Keep the internal-panel PSR workaround used on this machine under Arch.
  boot.kernelParams = [ "amdgpu.dcdebugmask=0x10" ];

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
}
