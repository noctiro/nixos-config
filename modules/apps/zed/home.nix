{ lib, osConfig, ... }:

let
  fonts = osConfig.fleet.desktop.primaryFonts;
in
{
  programs.zed-editor = {
    enable = true;
    package = lib.mkIf (osConfig.fleet.apps.zed.package != null) (lib.mkDefault null);
    userSettings = {
      ui_font_family = fonts.sans;
      ui_font_size = 16;
      buffer_font_family = fonts.mono;
      buffer_font_size = 15;
      terminal.font_family = fonts.mono;
    };
  };
}
