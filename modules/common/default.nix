{ pkgs, ... }:

{
  imports = [ ./apparmor ];

  programs.git.enable = true;
  environment.systemPackages = with pkgs; [ curl jq just openssl psmisc ripgrep rsync ];

  networking.firewall.enable = true;
  boot.kernel.sysctl."kernel.dmesg_restrict" = 1;

  nix = {
    channel.enable = false;
    settings.experimental-features = [ "nix-command" "flakes" ];
  };
}
