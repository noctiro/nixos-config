{ pkgs, ... }:

{
  imports = [ ../modules/apparmor ];

  networking.firewall.enable = true;
  boot.kernel.sysctl."kernel.dmesg_restrict" = 1;

  nix = {
    channel.enable = false;
    settings.experimental-features = [ "nix-command" "flakes" ];
  };

  programs.git.enable = true;

  environment.systemPackages = with pkgs; [
    curl
    jq
    ripgrep
    rsync
  ];
}
