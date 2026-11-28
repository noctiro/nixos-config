{
  nixpkgs.config.allowUnfreePackages = [ "steam" "steam-unwrapped" ];
  programs.steam.enable = true;
  programs.gamemode = {
    enable = true;
    enableRenice = false;
    settings.general.disable_splitlock = 0;
  };
}
