{ config, lib, ... }:

let
  inherit (lib) mkOption types;
  filesCfg = config.fleet.userFiles;
  personalUser = config.fleet.personal.user;
  # Keep /etc/nixos-personal stable so existing tmpfiles "L" symlinks in user homes stay valid.
  etcPath = name: "nixos-personal/${name}";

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
  options.fleet = {
    apps = mkOption {
      type = types.attrsOf (types.coercedTo types.package (package: { inherit package; }) application);
      default = { };
      description = "Programs keyed by name, with optional GNOME integration. A package value installs that package with the default settings.";
    };

    userFiles = {
      user = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "Account that receives the managed files, or null to disable deployment.";
      };
      files = mkOption {
        type = types.attrsOf (types.submodule {
          options = {
            target = mkOption {
              type = types.str;
              description = "Link path, using %h for the user's home directory.";
            };
            source = mkOption {
              type = types.path;
              description = "File to expose under /etc/nixos-personal.";
            };
          };
        });
        default = { };
        description = "Managed files keyed by their name under /etc/nixos-personal.";
      };
    };

    personal.user = mkOption {
      type = types.nullOr types.nonEmptyStr;
      default = null;
      description = "Login name of the desktop account to configure. Set it to deploy the personal user files.";
    };

    fonts.primary = mkOption {
      type = types.attrsOf types.str;
      internal = true;
      readOnly = true;
      default =
        let
          d = config.fonts.fontconfig.defaultFonts;
        in
        {
          sans = builtins.head (d.sansSerif ++ [ "sans-serif" ]);
          mono = builtins.head (d.monospace ++ [ "monospace" ]);
        };
      description = "Resolved primary sans and monospace font families from fontconfig defaults.";
    };
  };

  config = {
    environment.systemPackages = lib.concatMap
      (app: lib.optional (app.enable && app.package != null) app.package)
      (lib.attrValues config.fleet.apps);

    fleet.userFiles.user = lib.mkDefault personalUser;

    users.users = lib.mkIf (personalUser != null) {
      ${personalUser} = {
        isNormalUser = true;
        extraGroups = lib.optional config.networking.networkmanager.enable "networkmanager";
      };
    };

    environment.etc = lib.mkIf (filesCfg.user != null) (
      lib.mapAttrs' (name: entry:
        lib.nameValuePair (etcPath name) { inherit (entry) source; }
      ) filesCfg.files
    );

    systemd.user.tmpfiles.users = lib.mkIf (filesCfg.user != null && filesCfg.files != { }) {
      ${filesCfg.user}.rules = lib.mapAttrsToList (name: entry:
        "L ${entry.target} - - - - /etc/${etcPath name}"
      ) filesCfg.files;
    };
  };
}
