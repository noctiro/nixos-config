{ config, lib, ... }:

let
  cfg = config.fleet.userFiles;
  inherit (lib) mkOption types;
  etcPath = name: "nixos-personal/${name}";
in
{
  options.fleet.userFiles = {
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

  config = lib.mkIf (cfg.user != null) {
    environment.etc = lib.mapAttrs' (name: entry:
      lib.nameValuePair (etcPath name) { inherit (entry) source; }
    ) cfg.files;

    systemd.user.tmpfiles.users = lib.mkIf (cfg.files != { }) {
      ${cfg.user}.rules = lib.mapAttrsToList (name: entry:
        "L ${entry.target} - - - - /etc/${etcPath name}"
      ) cfg.files;
    };
  };
}
