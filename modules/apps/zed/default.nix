{ config, lib, ... }:

{
  fleet.apps.zed = {
    home = ./home.nix;
    shortcut.command = lib.mkIf (config.fleet.apps.zed.package == null) (lib.mkDefault "zeditor");
  };
}
