{ lib, pkgs, ... }:

{
  services.upower.enable = true;
  services.power-profiles-daemon.enable = false;
  services.tlp = {
    enable = true;
    settings = {
      TLP_AUTO_SWITCH = 1;

      # NixOS derives AC and BAT governors from powerManagement.cpuFreqGovernor when set.
      CPU_SCALING_GOVERNOR_ON_AC = lib.mkOptionDefault "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = lib.mkOptionDefault "powersave";
      CPU_SCALING_GOVERNOR_ON_SAV = lib.mkDefault "powersave";

      CPU_ENERGY_PERF_POLICY_ON_AC = lib.mkDefault "performance";
      CPU_ENERGY_PERF_POLICY_ON_BAT = lib.mkDefault "balance_power";
      CPU_ENERGY_PERF_POLICY_ON_SAV = lib.mkDefault "power";

      PCIE_ASPM_ON_BAT = lib.mkDefault "powersupersave";
      RUNTIME_PM_ON_BAT = lib.mkDefault "auto";
    };
  };
  environment.systemPackages = [ pkgs.brightnessctl ];
}
