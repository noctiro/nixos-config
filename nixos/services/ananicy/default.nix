{ config, lib, pkgs, ... }:

{
  services.ananicy = {
    enable = lib.mkDefault true;
    package = pkgs.ananicy-cpp;
    rulesProvider = "${./rules}";
    settings = {
      # Keep cgroup placement under systemd, including for realtime tasks.
      apply_cgroup = false;
      apply_nice = true;
      apply_ionice = true;
      apply_sched = true;
      apply_latnice = false;
      cgroup_realtime_workaround = false;
      check_freq = 60;
      loglevel = "info";
    };
  };

  systemd.services.ananicy-cpp = lib.mkIf config.services.ananicy.enable {
    restartTriggers = [ config.environment.etc."ananicy.d".source ];
  };
}
