{ lib, ... }:

{
  imports = [ ./base.nix ];
  networking.nftables.enable = true;

  services.openssh = {
    enable = true;
    openFirewall = lib.mkDefault true;
    settings = {
      AuthenticationMethods = "publickey";
      PubkeyAuthentication = true;
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = lib.mkDefault "prohibit-password";
      AllowAgentForwarding = lib.mkDefault false;
      X11Forwarding = false;
    };
  };

  services.fail2ban = {
    enable = true;
    maxretry = lib.mkDefault 5;
  };
}
