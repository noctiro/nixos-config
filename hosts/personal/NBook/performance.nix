{
  # Leave room for the interactive desktop during local package builds.
  nix = {
    daemonCPUSchedPolicy = "batch";
    settings = {
      max-jobs = 2;
      cores = 6;
    };
  };

  boot.kernelParams = [ "amd_pstate=active" "zswap.enabled=0" ];
  boot.kernelModules = [ "tcp_bbr" ];
  boot.kernel.sysctl = {
    "net.ipv4.tcp_congestion_control" = "bbr";
    "vm.swappiness" = 60;
    "vm.page-cluster" = 0;
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 25;
    priority = 100;
  };

  hardware.block.scheduler."nvme[0-9]*" = "kyber";
}
