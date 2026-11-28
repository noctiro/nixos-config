{ pkgs, ... }:

{
  services.upower.enable = true;
  services.power-profiles-daemon.enable = false;
  services.tlp = {
    enable = true;
    settings.TLP_AUTO_SWITCH = 1;
  };
  environment.systemPackages = [ pkgs.brightnessctl ];
}
