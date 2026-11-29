{ config, lib, pkgs, ... }:

let
  format = pkgs.formats.yaml { };
  cfg = config.fleet.hermes;
  managedGateway = config.fleet.personal.user != null && (cfg.sandboxes.enable || cfg.computerUse.enable);
in
{
  imports = [ ./computer-use.nix ./sandboxes.nix ./gateway.nix ];

  options.fleet.hermes.settings = lib.mkOption {
    type = lib.types.attrsOf format.type;
    default = { };
    example = { webapp.enabled = true; };
    description = ''
      Non-secret settings for local Hermes profiles. Hermes applies these fields
      from /etc/hermes/config.yaml over the user's configuration.
    '';
  };

  config = lib.mkIf config.fleet.apps.hermes-agent.enable {
    environment.etc."hermes/config.yaml" = lib.mkIf (cfg.settings != { }) {
      source = format.generate "hermes-config.yaml" cfg.settings;
    };
    fleet.hermes.settings = lib.mkIf managedGateway (import ./policy.nix {
      inherit lib;
      sandboxes = cfg.sandboxes.enable;
      computerUse = cfg.computerUse.enable;
    });
  };
}
