{ pkgs, fonts }:

(pkgs.formats.json { }).generate "zed-settings.json" {
  ui_font_family = fonts.sans;
  ui_font_size = 16;
  buffer_font_family = fonts.mono;
  buffer_font_size = 15;
  terminal.font_family = fonts.mono;
}
