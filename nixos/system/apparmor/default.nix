{ config, lib, ... }:

{
  security.apparmor = {
    enable = true;
    policies.systemd-timesyncd = {
      state = "enforce";
      path = ./systemd-timesyncd.profile;
    };
  };

  # Both units start before sysinit.target. Order them explicitly so the
  # daemon's first exec after boot already matches the loaded policy.
  systemd.services.systemd-timesyncd = lib.mkIf config.services.timesyncd.enable {
    after = [ "apparmor.service" ];
    requires = [ "apparmor.service" ];
  };
}
