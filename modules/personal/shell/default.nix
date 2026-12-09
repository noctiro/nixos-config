{ config, lib, pkgs, ... }:

let
  user = config.fleet.userFiles.user;
in
{
  imports = [
    ../fleet.nix
    ./zsh.nix
  ];

  fleet.apps = lib.mapAttrs (_: package: { package = lib.mkDefault package; }) {
    inherit (pkgs)
      btop
      croc
      fastfetch
      fd
      ffmpeg
      libwebp
      pciutils
      zellij
      ;
  };

  fleet.userFiles.files."ssh-config" = {
    target = "%h/.ssh/config";
    source = ./ssh-config;
  };

  systemd.user.tmpfiles.users = lib.mkIf (user != null) {
    ${user}.rules = [ "d %h/.ssh 0700 - - -" ];
  };
}
