{ config, lib, pkgs, ... }:

let
  user = config.fleet.userFiles.user;
in
{
  imports = [ ../user-files.nix ];

  fleet.userFiles.files."ssh-config" = {
    target = "%h/.ssh/config";
    source = pkgs.writeText "ssh-config" (builtins.readFile ./config);
  };

  systemd.user.tmpfiles.users = lib.mkIf (user != null) {
    ${user}.rules = [ "d %h/.ssh 0700 - - -" ];
  };
}
