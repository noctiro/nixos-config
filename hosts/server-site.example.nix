{ nixosModules, ... }:

{
  imports = [
    nixosModules.server
    ./hardware-configuration.nix
  ];
  users.users.root.openssh.authorizedKeys.keyFiles = [ ./admin.pub ];
  system.stateVersion = "26.05"; # Use the value from the installed system.
}
