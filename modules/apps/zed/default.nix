{ config, lib, pkgs, ... }:

{
  imports = [ ../default.nix ../../desktop/fonts/primary.nix ../../user-files.nix ];

  fleet.apps.zed = {
    package = lib.mkDefault pkgs.zed-editor;
    shortcut.command = lib.mkIf (config.fleet.apps.zed.package == null) (lib.mkDefault "zeditor");
  };

  fleet.userFiles.files."zed-settings.json" = lib.mkIf config.fleet.apps.zed.enable {
    target = "%h/.config/zed/settings.json";
    source = import ./config.nix { inherit pkgs; fonts = config.fleet.desktop.primaryFonts; };
  };
}
