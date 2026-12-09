{ config, lib, pkgs, extraPackages ? { }, ... }:

let
  extra = name: extraPackages.${name} or null;
  fonts = config.fleet.fonts.primary;
  uuRemote = config.fleet.apps.uu-remote-linux or null;

  kittyConf = pkgs.writeText "kitty.conf" ''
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
  '';
in
{
  imports = [ ./fleet.nix ];

  programs.localsend.enable = lib.mkDefault true;

  fleet.apps = {
    kitty = {
      package = lib.mkDefault pkgs.kitty;
      favorite = lib.mkDefault "kitty.desktop";
      favoriteOrder = lib.mkDefault 20;
      shortcut = {
        name = lib.mkDefault "Kitty";
        binding = lib.mkDefault "<Super>t";
      };
    };

    librewolf.package = lib.mkDefault (pkgs.librewolf.override {
      nativeMessagingHosts = config.programs.firefox.nativeMessagingHosts.packages;
    });
  } // lib.mapAttrs (_: package: { package = lib.mkDefault package; })
    (lib.filterAttrs (_: pkg: pkg != null) {
      # Browsers
      inherit (pkgs) chromium;
      tor-browser = extra "tor-browser";

      # Terminals
      tabby-terminal = extra "tabby-terminal";

      # Communication
      inherit (pkgs) ayugram-desktop thunderbird;
      sable = extra "sable";
      vesktop = extra "vesktop";

      # Media & creation
      inherit (pkgs) livecaptions mpv obs-studio;
      cider = extra "cider";

      # Productivity & remote
      inherit (pkgs) libreoffice qbittorrent;
      anytype = extra "anytype";
      uu-remote-linux = extra "uu-remote-linux";
      vetta = extra "vetta";
    });

  fleet.userFiles.files."kitty.conf" = lib.mkIf config.fleet.apps.kitty.enable {
    target = "%h/.config/kitty/kitty.conf";
    source = kittyConf;
  };

  xdg.mime.defaultApplications = lib.mkMerge [
    (lib.mkIf config.fleet.apps.librewolf.enable (lib.genAttrs [
      "text/html"
      "application/xhtml+xml"
      "x-scheme-handler/http"
      "x-scheme-handler/https"
    ] (_: lib.mkDefault "librewolf.desktop")))
    (lib.mkIf ((config.fleet.apps ? sable) && config.fleet.apps.sable.enable) {
      "x-scheme-handler/matrix" = lib.mkDefault "moe.sable.client.desktop";
    })
  ];

  # Make the user unit available for the desktop launcher to start on demand.
  systemd.packages = lib.optional (uuRemote != null && uuRemote.enable && uuRemote.package != null)
    uuRemote.package;
}
