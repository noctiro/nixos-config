{ config, lib, pkgs, ... }:

let
  format = pkgs.formats.yaml { };
  settings = config.fleet.hermes.settings;
in
{
  imports = [ ./computer-use.nix ./gateway.nix ];

  options.fleet.hermes.settings = lib.mkOption {
    type = lib.types.attrsOf format.type;
    default = { };
    description = ''
      Non-secret settings enforced for every local Hermes profile through
      /etc/hermes/config.yaml. Keep interactive preferences in the user's profile.
    '';
  };

  config.environment.etc."hermes/config.yaml" =
    lib.mkIf (config.fleet.apps.hermes-agent.enable && settings != { }) {
      source = format.generate "hermes-config.yaml" settings;
    };
}
