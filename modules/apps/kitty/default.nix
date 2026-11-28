{ lib, pkgs, ... }:

{
  fleet.apps.kitty = {
    package = lib.mkDefault pkgs.kitty;
    home = ./home.nix;
    favorite = lib.mkDefault "kitty.desktop";
    favoriteOrder = lib.mkDefault 20;
    shortcut = {
      name = lib.mkDefault "Kitty";
      binding = lib.mkDefault "<Super>t";
    };
  };
}
