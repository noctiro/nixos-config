{ config, lib, pkgs, ... }:

let
  jdks = config.fleet.development.zuluPackages or [ ];
  prismlauncher =
    if jdks == [ ]
    then pkgs.prismlauncher
    else pkgs.prismlauncher.override { inherit jdks; };
in
{
  imports = [ ./fleet.nix ];

  nixpkgs.config.allowUnfreePackages = [ "steam" "steam-unwrapped" ];
  programs.steam.enable = true;
  programs.gamemode = {
    enable = true;
    enableRenice = false;
    settings.general.disable_splitlock = 0;
  };

  fleet.apps.prismlauncher.package = lib.mkDefault prismlauncher;
}
