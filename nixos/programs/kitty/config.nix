{ pkgs, fonts }:

pkgs.writeText "kitty.conf" ''
  font_family ${fonts.mono}
  font_size 12
  include ${pkgs.kitty-themes}/share/kitty-themes/themes/Tomorrow_Night_Eighties.conf

  background_opacity 0.82
  background_blur 32
  window_padding_width 12
  tab_bar_edge top
  tab_bar_style powerline
  tab_powerline_style round
  tab_bar_margin_width 12
  tab_bar_margin_height 8 4

  cursor_shape beam
  cursor_beam_thickness 1.8
  cursor_blink_interval 0
  cursor_trail 100
  cursor_trail_decay 0.06 0.16

  shell_integration enabled
  linux_display_server wayland
  scrollback_lines 10000
  enable_audio_bell no
  map ctrl+shift+t launch --type=tab --cwd=current
  map ctrl+shift+enter launch --type=window --cwd=current
''
