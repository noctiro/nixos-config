{ nixvim }:
{ lib, ... }:

{
  imports = [ nixvim.nixosModules.nixvim ];

  programs.nano.enable = false;

  programs.nixvim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    nixpkgs.useGlobalPackages = true;

    # Keep the common closure minimal on headless servers; hosts can override if needed.
    withNodeJs = lib.mkDefault false;
    withPerl = lib.mkDefault false;
    withPython3 = lib.mkDefault false;
    withRuby = lib.mkDefault false;

    # Desktop already installs wl-clipboard; headless SSH falls back to Neovim's built-in OSC 52.
    clipboard.register = lib.mkDefault "unnamedplus";

    opts = {
      number = true;
      relativenumber = true;
      cursorline = true;
      signcolumn = "yes";
      scrolloff = 4;

      expandtab = true;
      shiftwidth = 2;
      tabstop = 2;
      softtabstop = 2;
      smartindent = true;

      ignorecase = true;
      smartcase = true;
      incsearch = true;
      hlsearch = true;

      undofile = true;
      updatetime = 250;
      mouse = "a";
      termguicolors = true;
      splitbelow = true;
      splitright = true;
    };
  };
}
