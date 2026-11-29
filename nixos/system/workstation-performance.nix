{
  nix.daemonCPUSchedPolicy = "batch";

  boot.kernelParams = [ "zswap.enabled=0" ];
  boot.kernelModules = [ "tcp_bbr" ];
  boot.kernel.sysctl = {
    "net.ipv4.tcp_congestion_control" = "bbr";
    "vm.swappiness" = 60;
    "vm.page-cluster" = 0;
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    priority = 100;
  };
}
