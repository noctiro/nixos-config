{ lib, pkgs, ... }:

{
  imports = [ ./binaries.nix ./fonts ./gnome.nix ];

  environment.systemPackages = [ pkgs.wl-clipboard ];
  environment.sessionVariables.NIXOS_OZONE_WL = lib.mkDefault "1";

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
