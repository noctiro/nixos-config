{ config, lib, ... }:

let
  user = config.fleet.personal.user;
in
{
  options.fleet.personal.user = lib.mkOption {
    type = lib.types.nullOr lib.types.nonEmptyStr;
    default = null;
    description = "Login name of the desktop account to configure. Set it to deploy the personal user files.";
  };

  config = lib.mkIf (user != null) {
    users.users.${user} = {
      isNormalUser = true;
      extraGroups = lib.optional config.networking.networkmanager.enable "networkmanager";
    };
  };
}
