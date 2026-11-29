{ extraPackagesFor }:
{ config, lib, pkgs, ... }:

let
  extraPackages = extraPackagesFor pkgs;
in
{
  imports = [
    ./base.nix
    ../desktop
    ../programs/zed
    ../programs/development
    ../programs/zsh
    ../programs/ssh-client
    ../users/personal.nix
    ../services/mihomo
    ../services/ananicy
  ];

  networking.networkmanager.enable = true;
  services.flatpak.enable = false;
  environment.sessionVariables.NIXOS_OZONE_WL = "1";
  programs.git.config.init.defaultBranch = "main";
  programs.localsend.enable = lib.mkDefault true;

  fleet.apps = lib.mapAttrs (_: package: { package = lib.mkDefault package; }) {
    inherit (pkgs) btop element-desktop fastfetch fd gh libreoffice pciutils qbittorrent zellij;
    inherit (extraPackages) anytype cc-switch cider codex hermes-agent tabby-terminal tor-browser vesktop;
    librewolf = pkgs.librewolf.override {
      nativeMessagingHosts = config.programs.firefox.nativeMessagingHosts.packages;
    };
    prismlauncher = pkgs.prismlauncher.override { jdks = config.fleet.development.zuluPackages; };
  };

  fleet.userFiles.user = lib.mkDefault config.fleet.personal.user;
}
