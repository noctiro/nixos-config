{ lib, pkgs, ... }:

{
  imports = [
    ./nix-ld.nix
    ./fonts.nix
    ./gnome.nix
  ];

  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  environment.systemPackages = [ pkgs.wl-clipboard ];
  environment.sessionVariables = {
    NIXOS_OZONE_WL = lib.mkDefault "1";
    XKB_CONFIG_ROOT = lib.mkDefault "${pkgs.xkeyboard-config}/share/X11/xkb";
  };

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
  i18n.inputMethod = {
    enable = lib.mkDefault true;
    type = lib.mkDefault "ibus";
    ibus = {
      engines = lib.mkDefault [ pkgs.ibus-engines.rime ];
      waylandFrontend = lib.mkDefault true;
    };
  };
}
