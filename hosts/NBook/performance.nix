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
  services.fstrim.enable = true;

  services.tlp.settings = {
    CPU_SCALING_GOVERNOR_ON_AC = "performance";
    CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
    CPU_SCALING_GOVERNOR_ON_SAV = "powersave";
    CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
    CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";
    CPU_ENERGY_PERF_POLICY_ON_SAV = "power";
    PCIE_ASPM_ON_BAT = "powersupersave";
    RUNTIME_PM_ON_BAT = "auto";
  };
}
