{ config, lib, ... }:

let
  user = config.fleet.personal.user;
in
{
  imports = [ ./files.nix ];

  options.fleet.personal.user = lib.mkOption {
    type = lib.types.nullOr lib.types.nonEmptyStr;
    default = null;
    description = "Login name of the desktop account to configure. Set it to deploy the personal user files.";
  };

  config = {
    fleet.userFiles.user = lib.mkDefault user;
    users.users = lib.mkIf (user != null) {
      ${user} = {
        isNormalUser = true;
        extraGroups = lib.optional config.networking.networkmanager.enable "networkmanager";
      };
    };
  };
}
