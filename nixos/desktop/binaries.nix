{ lib, pkgs, ... }:

{
  environment.sessionVariables.XKB_CONFIG_ROOT = lib.mkDefault "${pkgs.xkeyboard-config}/share/X11/xkb";

  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      # Graphics, OpenGL, Vulkan, Wayland
      libdrm
      libepoxy
      libglvnd
      libxkbcommon
      mesa
      vulkan-loader
      wayland

      # X11 and XCB
      libx11
      libxcb
      libxcb-cursor
      libxcb-image
      libxcb-keysyms
      libxcb-render-util
      libxcb-util
      libxcb-wm
      libxcomposite
      libxcursor
      libxdamage
      libxext
      libxfixes
      libxi
      libxinerama
      libxrandr
      libxrender
      libxscrnsaver
      libxtst

      # GTK, GLib, text, and images
      at-spi2-core
      cairo
      fontconfig
      freetype
      fribidi
      gdk-pixbuf
      glib
      graphite2
      gtk3
      harfbuzz
      libdatrie
      libjpeg
      libjpeg8
      libpng
      libthai
      pango
      pixman

      # Audio
      alsa-lib
      libpulseaudio
      pipewire

      # System, IPC, security, and common runtime libraries
      brotli
      cups
      dbus
      e2fsprogs
      expat
      fuse3
      icu
      keyutils
      libbsd
      libcap
      libffi
      libgcrypt
      libgpg-error
      libkrb5
      libmd
      libsecret
      libselinux
      lz4
      nspr
      nss
      pcre2
      sqlite
    ];
  };
}
