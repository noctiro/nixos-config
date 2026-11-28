{ lib, pkgs, ... }:

{
  imports = [ ./fonts ./gnome.nix ../programs/kitty ];

  environment.systemPackages = [ pkgs.wl-clipboard ];
  fleet.apps = {
    loupe.package = lib.mkDefault pkgs.loupe;
    nautilus = {
      package = lib.mkDefault pkgs.nautilus;
      favorite = lib.mkDefault "org.gnome.Nautilus.desktop";
      favoriteOrder = lib.mkDefault 10;
    };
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
