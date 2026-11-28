{ lib, extraPackagesFor }:

{
  base = ./roles/base.nix;
  server = ./roles/server.nix;
  personal = lib.modules.importApply ./roles/personal.nix { inherit extraPackagesFor; };

  desktop = ./desktop;
  development = ./programs/development;
  gaming = ./programs/gaming.nix;
  laptop = ./system/laptop-power.nix;
}
