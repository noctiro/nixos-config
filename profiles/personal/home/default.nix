{ lib, ... }:

{
  imports = [
    ../../../modules/apps/home.nix
    ../../../modules/development/gradle.nix
    ./fzf.nix
    ./shell.nix
    ./ssh
  ];

  home.stateVersion = lib.mkDefault "26.05";
  xdg.enable = true;

  programs.git = {
    enable = true;
    settings.init.defaultBranch = "main";
  };
}
