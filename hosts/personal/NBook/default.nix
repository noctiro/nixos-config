{ config, lib, pkgs, nixosModules, disko, lanzaboote, ... }:

let
  user = config.fleet.personal.user;
in
{
  imports = [
    nixosModules.laptop
    nixosModules.gaming
    disko.nixosModules.disko
    lanzaboote.nixosModules.lanzaboote
    ./graphics.nix
    ./performance.nix
    ./secure-boot.nix
    ./storage.nix
  ];

  system.stateVersion = "26.05";
  nix.settings.substituters = [ "https://mirrors.ustc.edu.cn/nix-channels/store?priority=30" ];
  environment.systemPackages = [ pkgs.chromium ];
  time.timeZone = lib.mkDefault "Asia/Singapore";
  i18n.defaultLocale = lib.mkDefault "en_US.UTF-8";
  fleet.personal.user = lib.mkDefault "noctiro";
  users = lib.mkIf (user != null) {
    users.${user} = {
      uid = lib.mkDefault 1000;
      group = user;
      shell = pkgs.zsh;
      extraGroups = [ "wheel" ];
    };
    groups.${user}.gid = lib.mkDefault 1000;
  };

  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;
  hardware.bluetooth.enable = true;
}
