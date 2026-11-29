{
  # Leave room for the interactive desktop during local package builds.
  nix.settings = {
    max-jobs = 2;
    cores = 6;
  };
  zramSwap.memoryPercent = 25;
  boot.kernelParams = [ "amd_pstate=active" ];
  hardware.block.scheduler."nvme[0-9]*" = "kyber";
}
