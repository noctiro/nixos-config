{ lib, ... }:

{
  imports = [
    ../common
    ./fleet.nix
    ./desktop
    ./apps.nix
    ./dev.nix
    ./shell
    ./mihomo
    ./performance
  ];

  nixpkgs.config.allowUnfree = true;
  networking.networkmanager.enable = true;
  services.flatpak.enable = false;
  # Live systemd job tree on the boot/shutdown console.
  services.bootvine.enable = lib.mkDefault true;
}
