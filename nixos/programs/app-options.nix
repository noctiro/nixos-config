{ config, lib, ... }:

let
  inherit (lib) mkOption types;
  optional = type: description: mkOption {
    type = types.nullOr type;
    default = null;
    inherit description;
  };
  application = types.submodule ({ name, config, ... }: {
    options = {
      enable = mkOption {
        type = types.bool;
        default = true;
        description = "Install the program and apply its configured desktop integration.";
      };
      package = optional types.package "Package to install system-wide.";
      favorite = optional types.str "Desktop file ID to pin in GNOME.";
      favoriteOrder = mkOption {
        type = types.int;
        default = 100;
        description = "Position among pinned applications. Smaller numbers appear first.";
      };
      shortcut = {
        binding = optional types.str "GNOME key combination that launches this application.";
        name = mkOption { type = types.str; default = name; description = "Shortcut label."; };
        command = mkOption {
          type = types.str;
          default = if config.package == null then name else lib.getExe config.package;
          defaultText = lib.literalExpression "if config.package == null then name else lib.getExe config.package";
          description = "Command launched by the shortcut.";
        };
      };
    };
  });
in
{
  options.fleet.apps = mkOption {
    type = types.attrsOf (types.coercedTo types.package (package: { inherit package; }) application);
    default = { };
    description = "Programs keyed by name, with optional GNOME integration. A package value installs that package with the default settings.";
  };

  config.environment.systemPackages = lib.concatMap
    (app: lib.optional (app.enable && app.package != null) app.package)
    (lib.attrValues config.fleet.apps);
}
