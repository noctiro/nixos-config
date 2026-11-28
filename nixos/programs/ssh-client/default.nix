{ config, lib, ... }:

let
  user = config.fleet.userFiles.user;
in
{
  imports = [ ../../users/files.nix ];

  fleet.userFiles.files."ssh-config" = {
    target = "%h/.ssh/config";
    source = ./config;
  };

  systemd.user.tmpfiles.users = lib.mkIf (user != null) {
    ${user}.rules = [ "d %h/.ssh 0700 - - -" ];
  };
}
