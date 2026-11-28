{ lib, nixosModules, ... }:

{
  imports = [ nixosModules.server ];

  system.stateVersion = lib.mkDefault "26.05";
}
