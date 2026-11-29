{ config, lib, pkgs, ... }:

{
  services.ananicy = {
    enable = lib.mkDefault true;
    package = pkgs.ananicy-cpp;
    rulesProvider = "${./rules}";
    settings = {
      # Named CPU policies own only nice. Keep systemd and RTKit in control of the other settings.
      apply_nice = true;
      apply_cgroup = false;
      cgroup_load = false;
      cgroup_realtime_workaround = false;
      apply_cpuset = false;
      apply_sched = false;
      apply_latnice = false;
      apply_ionice = false;
      apply_ioclass = false;
      apply_oom_score_adj = false;
      loglevel = "info";
    };
  };

  systemd.services.ananicy-cpp = lib.mkIf config.services.ananicy.enable {
    restartTriggers = [ config.environment.etc."ananicy.d".source ];
  };
}
