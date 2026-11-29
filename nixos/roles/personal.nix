{ extraPackagesFor }:
{ config, lib, pkgs, ... }:

let
  extraPackages = extraPackagesFor pkgs;
in
{
  imports = [
    ./base.nix
    ../desktop
    ../programs/development
    ../programs/kitty
    ../programs/librewolf.nix
    ../programs/ssh-client
    ../programs/zed
    ../programs/zsh
    ../services/ananicy
    ../services/hermes
    ../services/mihomo
    ../users/personal.nix
  ];

  networking.networkmanager.enable = true;
  services.flatpak.enable = false;
  programs.git.config.init.defaultBranch = "main";
  programs.localsend.enable = lib.mkDefault true;
  fleet.hermes.computerUse.package = lib.mkDefault extraPackages.cua-driver;
  xdg.mime.defaultApplications."x-scheme-handler/matrix" = lib.mkIf config.fleet.apps.sable.enable
    (lib.mkDefault "moe.sable.client.desktop");

  fleet.apps = lib.mapAttrs (_: package: { package = lib.mkDefault package; }) {
    inherit (pkgs) btop chromium fastfetch fd gh libreoffice pciutils qbittorrent thunderbird zellij;
    inherit (extraPackages) anytype cc-switch cider codex hermes-agent sable tabby-terminal tor-browser vesktop;
    prismlauncher = pkgs.prismlauncher.override { jdks = config.fleet.development.zuluPackages; };
  };
}
