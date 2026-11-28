{ pkgs, ... }:

{
  imports = [ ../apps ../apps/kitty ./fonts ./gnome.nix ];

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
  i18n.inputMethod = {
    enable = true;
    type = "ibus";
    ibus = {
      engines = [ pkgs.ibus-engines.rime ];
      waylandFrontend = true;
    };
  };
  environment.systemPackages = [ pkgs.wl-clipboard ];
}
