{ config, lib, pkgs, ... }:

let
  user = config.fleet.personal.user;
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
  nix.settings.substituters = [ "https://mirrors.ustc.edu.cn/nix-channels/store?priority=30" ];

  services.bootvine.enable = lib.mkDefault true;
  fleet.hermes.settings = {
    webapp.enabled = lib.mkDefault true;
    agent.max_turns = lib.mkDefault 150;
    agent.reasoning_effort = lib.mkDefault "medium";
  };
}
