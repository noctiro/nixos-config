{ config, lib, pkgs, ... }:

{
  imports = [ ../app-options.nix ../../users/files.nix ];

  fleet.apps.zed = {
    package = lib.mkDefault pkgs.zed-editor;
    shortcut.command = lib.mkIf (config.fleet.apps.zed.package == null) (lib.mkDefault "zeditor");
  };

  fleet.userFiles.files."zed-settings.json" = lib.mkIf config.fleet.apps.zed.enable {
    target = "%h/.config/zed/global_settings.json";
    source = import ./config.nix {
      inherit pkgs;
      fonts = import ../../desktop/fonts/primary.nix config.fonts.fontconfig.defaultFonts;
    };
  };
}
