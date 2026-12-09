{
  imports = [ ../common ./ssh.nix ];
  networking.nftables.enable = true;
}
