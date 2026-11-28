{ lib, ... }:

{
  imports = [
    ../base.nix
    ../../modules/desktop
    ./apps.nix
    ../../modules/development
    ../../modules/mihomo
    ../../modules/ananicy
    ./account.nix
  ];

  networking.networkmanager.enable = true;
  time.timeZone = lib.mkDefault "Asia/Singapore";
  i18n.defaultLocale = lib.mkDefault "en_US.UTF-8";

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
  };
}
