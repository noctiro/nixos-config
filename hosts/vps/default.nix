{ lib, ... }:

{
  imports = [ ../../profiles/server.nix ];

  system.stateVersion = lib.mkDefault "26.05";
}
