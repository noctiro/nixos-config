{ lib, extraPackagesFor }:

{
  base = ./roles/base.nix;
  server = ./roles/server.nix;
  personal = lib.modules.importApply ./roles/personal.nix { inherit extraPackagesFor; };

  # The public standalone desktop preset includes Kitty and its GNOME shortcut.
  desktop.imports = [ ./desktop ./programs/kitty ];
  development = ./programs/development;
  gaming = ./programs/gaming.nix;
  laptop = ./system/laptop-power.nix;
  workstationPerformance = ./system/workstation-performance.nix;
}
