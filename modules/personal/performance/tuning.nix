{ lib, ... }:

let
  # Kept for the compositor, input, audio and portals in the user's session.slice. The root
  # cgroup only hands protection to its direct children, so user.slice carries the same values;
  # memory_recursiveprot passes them down through user-UID.slice and user@UID.service.
  desktopReserve = {
    MemoryMin = lib.mkDefault "512M";
    MemoryLow = lib.mkDefault "1G";
  };
  # systemd-oomd kills the app scope or service under these slices that swaps or stalls most.
  killOnMemoryExhaustion = {
    ManagedOOMSwap = "kill";
    ManagedOOMMemoryPressure = "kill";
    ManagedOOMMemoryPressureLimit = lib.mkDefault "50%";
  };
in
{
  nix.daemonCPUSchedPolicy = "batch";

  boot.kernelParams = [ "zswap.enabled=0" ];
  boot.kernelModules = [ "tcp_bbr" ];
  boot.kernel.sysctl = {
    "net.ipv4.tcp_congestion_control" = "bbr";
    # zram makes anonymous pages about as cheap to reclaim as file pages.
    "vm.swappiness" = 100;
    "vm.page-cluster" = 0;
    # Cap dirty pages so writeback through LUKS and Btrfs never queues gigabytes at once.
    "vm.dirty_background_bytes" = 134217728; # 128 MiB
    "vm.dirty_bytes" = 536870912; # 512 MiB
    # Wake kswapd earlier so allocations rarely fall into direct reclaim.
    "vm.watermark_scale_factor" = 100;
    # SysRq sync (16), remount read-only (32), signal and OOM kill (64), reboot and poweroff (128).
    "kernel.sysrq" = 240;
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    priority = 100;
    memoryPercent = lib.mkDefault 50;
  };

  # User apps are killed first, at 50% pressure in their own slices. Pressure above 80% in the
  # root or system slice is the last resort. enableUserSlices stays off: it would also make
  # session.slice a target.
  systemd.oomd = {
    enableRootSlice = true;
    enableSystemSlice = true;
    settings.OOM.DefaultMemoryPressureDurationSec = "20s";
  };

  # Local builds are throttled within their own limit and may be killed for swap use.
  systemd.services.nix-daemon.serviceConfig = {
    MemoryHigh = lib.mkDefault "50%";
    ManagedOOMSwap = "kill";
  };

  systemd.slices.user.sliceConfig = desktopReserve;
  systemd.user.slices = {
    session.sliceConfig = desktopReserve;
    # Reclaim applications before memory runs short for the session and the kernel.
    app.sliceConfig = killOnMemoryExhaustion // { MemoryHigh = lib.mkDefault "75%"; };
    background.sliceConfig = killOnMemoryExhaustion;
  };
}
