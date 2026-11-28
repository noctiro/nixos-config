{ pkgs, fonts }:

pkgs.writeText "kitty.conf" ''
  font_family ${fonts.mono}
  font_size 12
  include ${pkgs.kitty-themes}/share/kitty-themes/themes/tokyo_night_night.conf
  shell_integration enabled
  linux_display_server wayland
  scrollback_lines 10000
  window_padding_width 8
  tab_bar_style powerline
  enable_audio_bell no
  map ctrl+shift+t launch --type=tab --cwd=current
  map ctrl+shift+enter launch --type=window --cwd=current
''
