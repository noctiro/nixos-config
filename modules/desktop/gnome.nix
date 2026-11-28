{ config, lib, pkgs, ... }:

let
  fonts = config.fleet.desktop.primaryFonts;
  apps = lib.filterAttrs (_: app: app.enable) config.fleet.apps;
  favorites = lib.sortOn (app: app.favoriteOrder)
    (builtins.filter (app: app.favorite != null) (lib.attrValues apps));
  mediaKeys = "org/gnome/settings-daemon/plugins/media-keys";
  shortcuts = lib.mapAttrs' (name: app:
    lib.nameValuePair "${mediaKeys}/custom-keybindings/${name}" app.shortcut
  ) (lib.filterAttrs (_: app: app.shortcut.binding != null) apps);
  extensions = config.fleet.gnome.extensions;
  extensionIds = map (extension: extension.extensionUuid) extensions;
  # GVariant needs the element type when the last entry is removed.
  strings = values: if values == [ ] then lib.gvariant.mkEmptyArray lib.gvariant.type.string else values;
in
{
  options.fleet.gnome.extensions = lib.mkOption {
    type = lib.types.listOf lib.types.package;
    default = [ ];
    apply = lib.unique;
    description = "GNOME Shell extension packages to install and enable using their extensionUuid.";
  };

  config = {
    hardware.graphics.enable = true;
    services.desktopManager.gnome.enable = true;
    services.displayManager = {
      defaultSession = "gnome";
      gdm.enable = true;
    };
    services.xserver.enable = false;
    programs.xwayland.enable = true;

    services.gnome = {
      core-apps.enable = false;
      gnome-browser-connector.enable = false;
      gnome-initial-setup.enable = false;
      gnome-remote-desktop.enable = false;
      gnome-user-share.enable = false;
      rygel.enable = false;
    };
    environment.gnome.excludePackages = [ pkgs.gnome-tour ];
    services.avahi.enable = false;
    services.dleyna.enable = false;

    fleet.apps = {
      loupe.package = lib.mkDefault pkgs.loupe;
      nautilus = {
        package = lib.mkDefault pkgs.nautilus;
        favorite = lib.mkDefault "org.gnome.Nautilus.desktop";
        favoriteOrder = lib.mkDefault 10;
      };
    };
    fleet.gnome.extensions = [ pkgs.gnomeExtensions.blur-my-shell ];
    environment.systemPackages = [ pkgs.bibata-cursors ] ++ extensions;

    programs.dconf.profiles.user.databases = [
      {
        settings = shortcuts // {
          "${mediaKeys}".custom-keybindings = strings (map (path: "/${path}/") (builtins.attrNames shortcuts));
          "org/gnome/shell" = {
            enabled-extensions = strings extensionIds;
            favorite-apps = strings (map (app: app.favorite) favorites);
          };
          "org/gnome/desktop/interface" = {
            cursor-theme = "Bibata-Modern-Classic";
            cursor-size = 24;
            font-name = "${fonts.sans} 11";
            monospace-font-name = "${fonts.mono} 11";
          };
          "org/gnome/desktop/input-sources".sources = [
            (lib.gvariant.mkTuple [ "xkb" "us" ])
            (lib.gvariant.mkTuple [ "ibus" "rime" ])
          ];
          "org/gnome/desktop/peripherals/touchpad" = {
            tap-to-click = true;
            natural-scroll = true;
          };
        } // lib.optionalAttrs (lib.elem pkgs.gnomeExtensions.blur-my-shell.extensionUuid extensionIds) {
          "org/gnome/shell/extensions/blur-my-shell/applications".blur = false;
        };
      }
    ];
  };
}
