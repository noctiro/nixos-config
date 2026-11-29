{ config, lib, pkgs, ... }:

let
  fonts = import ./fonts/primary.nix config.fonts.fontconfig.defaultFonts;
  apps = lib.filterAttrs (_: app: app.enable) config.fleet.apps;
  favorites = lib.sortOn (app: app.favoriteOrder)
    (builtins.filter (app: app.favorite != null) (lib.attrValues apps));
  mediaKeys = "org/gnome/settings-daemon/plugins/media-keys";
  shortcuts = lib.mapAttrs' (name: app:
    lib.nameValuePair "${mediaKeys}/custom-keybindings/${name}" app.shortcut
  ) (lib.filterAttrs (_: app: app.shortcut.binding != null) apps);
  inputMethod = config.i18n.inputMethod;
  useRime = inputMethod.enable && inputMethod.type == "ibus"
    && lib.elem pkgs.ibus-engines.rime inputMethod.ibus.engines;
  xkb = config.services.xserver.xkb;
  variants = lib.splitString "," xkb.variant;
  keyboardSources = lib.concatLists (lib.imap0 (index: layout:
    let
      variant = if index < builtins.length variants then builtins.elemAt variants index else "";
    in
    lib.optional (layout != "") (lib.gvariant.mkTuple [
      "xkb" (layout + lib.optionalString (variant != "") "+${variant}")
    ])
  ) (lib.splitString "," xkb.layout));
  # GVariant needs the element type when the last entry is removed.
  strings = values: if values == [ ] then lib.gvariant.mkEmptyArray lib.gvariant.type.string else values;
in
{
  imports = [ ../programs/app-options.nix ./gnome-extensions.nix ];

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
    environment.systemPackages = [ pkgs.bibata-cursors ];

    programs.dconf.profiles.user.databases = [
      {
        settings = shortcuts // {
          "${mediaKeys}".custom-keybindings = strings (map (path: "/${path}/") (builtins.attrNames shortcuts));
          "org/gnome/shell".favorite-apps = strings (map (app: app.favorite) favorites);
          "org/gnome/desktop/interface" = {
            cursor-theme = "Bibata-Modern-Classic";
            cursor-size = lib.gvariant.mkInt32 24;
            font-name = "${fonts.sans} 11";
            monospace-font-name = "${fonts.mono} 11";
          };
          "org/gnome/desktop/peripherals/touchpad" = {
            tap-to-click = true;
            natural-scroll = true;
          };
        } // lib.optionalAttrs useRime {
          "org/gnome/desktop/input-sources".sources = keyboardSources ++ [
            (lib.gvariant.mkTuple [ "ibus" "rime" ])
          ];
        };
      }
    ];
  };
}
