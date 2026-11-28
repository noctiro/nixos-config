{ appPackages, lib, ... }:

let
  packages = {
    inherit (appPackages)
      anytype
      btop
      cc-switch
      cider
      codex
      element-desktop
      fd
      gh
      libreoffice
      openfang
      pciutils
      qbittorrent
      tabby-terminal
      tor-browser
      vesktop
      zellij
      ;
  };
in
{
  imports = [ ../../modules/apps/prismlauncher.nix ../../modules/apps/zed ];

  fleet.apps = lib.mapAttrs (_: package: { package = lib.mkDefault package; }) packages;

  programs.localsend.enable = lib.mkDefault true;
  services.flatpak.enable = false;
  environment.sessionVariables.NIXOS_OZONE_WL = "1";
}
