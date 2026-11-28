{ config, lib, ... }:

{
  imports = [ ./updater.nix ];

  services.mihomo = {
    enable = lib.mkDefault true;
    tunMode = lib.mkDefault true;
    # systemd loads this file at runtime. It contains private subscription data.
    configFile = lib.mkDefault "/etc/mihomo/config.yaml";
  };

  environment.systemPackages = lib.optional config.services.mihomo.enable config.services.mihomo.package;
  systemd.services.mihomo = lib.mkIf config.services.mihomo.enable {
    unitConfig.ConditionPathExists = config.services.mihomo.configFile;
  };
}
