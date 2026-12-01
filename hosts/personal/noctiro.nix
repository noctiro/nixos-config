{ config, lib, pkgs, uu-remote-linux, ... }:

let
  user = config.fleet.personal.user;
  uuRemote = config.fleet.apps.uu-remote-linux;
in
{
  fleet.personal.user = lib.mkDefault "noctiro";
  users = lib.mkIf (user != null) {
    users.${user} = {
      uid = lib.mkDefault 1000;
      group = user;
      shell = pkgs.zsh;
      extraGroups = [ "wheel" ];
    };
    groups.${user}.gid = lib.mkDefault 1000;
  };

  time.timeZone = lib.mkDefault "Asia/Singapore";
  i18n.defaultLocale = lib.mkDefault "en_US.UTF-8";
  nix.settings.substituters = [
    "https://mirrors.ustc.edu.cn/nix-channels/store?priority=30"
    "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store?priority=32"
    "https://mirror.sjtu.edu.cn/nix-channels/store?priority=34"
  ];

  fleet.apps.croc = pkgs.croc;
  fleet.apps.uu-remote-linux.package = uu-remote-linux.packages.${pkgs.stdenv.hostPlatform.system}.default;
  # Make the user unit available for the desktop launcher to start on demand.
  systemd.packages = lib.optional (uuRemote.enable && uuRemote.package != null) uuRemote.package;

  services.bootvine.enable = lib.mkDefault true;
}
