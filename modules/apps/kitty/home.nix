{ osConfig, ... }:

{
  programs.kitty = {
    enable = true;
    # The desktop module installs Kitty for the system-wide shortcut.
    package = null;
    font = {
      name = osConfig.fleet.desktop.primaryFonts.mono;
      size = 12;
    };
    themeFile = "tokyo_night_night";
    shellIntegration.enableZshIntegration = true;
    settings = {
      linux_display_server = "wayland";
      scrollback_lines = 10000;
      window_padding_width = 8;
      tab_bar_style = "powerline";
      enable_audio_bell = false;
    };
    keybindings = {
      "ctrl+shift+t" = "launch --type=tab --cwd=current";
      "ctrl+shift+enter" = "launch --type=window --cwd=current";
    };
  };
}
