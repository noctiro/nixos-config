{ config, lib, pkgs, ... }:

{
  imports = [ ../default.nix ../../desktop/fonts/primary.nix ../../user-files.nix ];

  fleet.apps.kitty = {
    package = lib.mkDefault pkgs.kitty;
    favorite = lib.mkDefault "kitty.desktop";
    favoriteOrder = lib.mkDefault 20;
    shortcut = {
      name = lib.mkDefault "Kitty";
      binding = lib.mkDefault "<Super>t";
    };
  };

  fleet.userFiles.files."kitty.conf" = lib.mkIf config.fleet.apps.kitty.enable {
    target = "%h/.config/kitty/kitty.conf";
    source = import ./config.nix { inherit pkgs; fonts = config.fleet.desktop.primaryFonts; };
  };
}
