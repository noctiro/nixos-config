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
    ../services/mihomo
    ../users/personal.nix
  ];

  _module.args.extraPackages = extraPackages;

  nixpkgs.config.allowUnfree = true;

  networking.networkmanager.enable = true;
  services.flatpak.enable = false;
  programs.git.config.init.defaultBranch = "main";
  programs.localsend.enable = lib.mkDefault true;
  xdg.mime.defaultApplications."x-scheme-handler/matrix" = lib.mkIf config.fleet.apps.sable.enable
    (lib.mkDefault "moe.sable.client.desktop");

  fleet.apps = lib.mapAttrs (_: package: { package = lib.mkDefault package; }) {
    # Command-line tools.
    inherit (pkgs) btop fastfetch fd gh pciutils zellij ffmpeg nixd;
    inherit (extraPackages) codex;

    # Desktop applications.
    inherit (pkgs) chromium libreoffice qbittorrent thunderbird ayugram-desktop livecaptions antigravity-ide obs-studio;
    inherit (extraPackages) anytype cc-switch cider sable tabby-terminal tor-browser vesktop;
    prismlauncher = pkgs.prismlauncher.override { jdks = config.fleet.development.zuluPackages; };
  };
}
