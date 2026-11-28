{ config, lib, pkgs, ... }:

{
  imports = [ ../app-options.nix ../../users/files.nix ];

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
    source = import ./config.nix {
      inherit pkgs;
      fonts = import ../../desktop/fonts/primary.nix config.fonts.fontconfig.defaultFonts;
    };
  };
}
