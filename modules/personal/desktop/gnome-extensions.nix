{ config, lib, pkgs, ... }:

let
  extensions = config.fleet.gnome.extensions;
  ids = map (extension: extension.extensionUuid) extensions;
in
{
  options.fleet.gnome.extensions = lib.mkOption {
    type = lib.types.listOf lib.types.package;
    default = [ ];
    apply = lib.unique;
    description = "GNOME Shell extension packages to install and enable using their extensionUuid.";
  };

  config = {
    fleet.gnome.extensions = with pkgs.gnomeExtensions; [
      appindicator
      blur-my-shell
      caffeine
      copyous
      dash-to-dock
      dynamic-music-pill
      vitals
      wallpaper-slideshow
    ];
    environment.systemPackages = extensions;
    programs.dconf.profiles.user.databases = [ {
      settings = {
        "org/gnome/shell".enabled-extensions =
          if ids == [ ] then lib.gvariant.mkEmptyArray lib.gvariant.type.string else ids;
      } // lib.optionalAttrs (lib.elem pkgs.gnomeExtensions.blur-my-shell.extensionUuid ids) {
        "org/gnome/shell/extensions/blur-my-shell/applications".blur = false;
      } // lib.optionalAttrs (lib.elem pkgs.gnomeExtensions.copyous.extensionUuid ids) {
        # Gda 6 can crash GNOME Shell when Copyous opens its SQLite database.
        "org/gnome/shell/extensions/copyous".database-backend = "json";
      };
    } ];
  };
}
