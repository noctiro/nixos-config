{ config, lib, pkgs, ... }:

{
  imports = [
    ../base.nix
    ../../modules/desktop
    ../../modules/apps/kitty
    ../../modules/apps/prismlauncher.nix
    ../../modules/apps/zed
    ../../modules/development
    ../../modules/shell
    ../../modules/ssh-client
    ../../modules/personal-account.nix
    ../../modules/mihomo
    ../../modules/ananicy
    ./apps.nix
  ];

  networking.networkmanager.enable = true;
  time.timeZone = lib.mkDefault "Asia/Singapore";
  i18n.defaultLocale = lib.mkDefault "en_US.UTF-8";

  programs.git.config.init.defaultBranch = "main";
  users.users.${config.fleet.personal.user}.shell = pkgs.zsh;
  fleet.userFiles.user = lib.mkDefault config.fleet.personal.user;
}
