{ config, lib, pkgs, ... }:

{
  imports = [ ./app-options.nix ];

  fleet.apps.librewolf.package = lib.mkDefault (pkgs.librewolf.override {
    nativeMessagingHosts = config.programs.firefox.nativeMessagingHosts.packages;
  });

  xdg.mime.defaultApplications = lib.mkIf config.fleet.apps.librewolf.enable
    (lib.genAttrs [
      "text/html"
      "application/xhtml+xml"
      "x-scheme-handler/http"
      "x-scheme-handler/https"
    ] (_: lib.mkDefault "librewolf.desktop"));
}
