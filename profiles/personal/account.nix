{ config, lib, pkgs, ... }:

let
  user = config.fleet.personal.user;
in
{
  options.fleet.personal.user = lib.mkOption {
    type = lib.types.str;
    default = "noctiro";
    description = "Login name of the personal desktop user managed by Home Manager.";
  };

  config = {
    programs.zsh = {
      enable = true;
      enableGlobalCompInit = false;
    };
    users.groups.${user}.gid = lib.mkDefault 1000;
    users.users.${user} = {
      isNormalUser = true;
      uid = lib.mkDefault 1000;
      group = user;
      shell = pkgs.zsh;
      extraGroups = [ "wheel" ]
        ++ lib.optional config.networking.networkmanager.enable "networkmanager";
    };
    home-manager.users.${user}.imports = [ ./home ];
  };
}
