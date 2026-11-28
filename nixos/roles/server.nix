{
  imports = [ ./base.nix ../services/ssh-server.nix ];
  networking.nftables.enable = true;
}
