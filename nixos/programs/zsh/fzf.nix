{ lib, pkgs, ... }:

let
  fd = "${lib.getExe pkgs.fd} --hidden --follow --exclude .git";
  colors = {
    fg = "#D7CCC8";
    bg = "#2d2622";
    hl = "#FF8A65";
    "fg+" = "#fcfbf2";
    "bg+" = "#3e362f";
    "hl+" = "#FFAB91";
    prompt = "#BCAAA4";
    pointer = "#FF7043";
    marker = "#A1887F";
    border = "#4a433d";
    info = "#C9B8B0";
    spinner = "#C9B8B0";
    header = "#E8DDD9";
    gutter = "#2d2622";
  };
  palette = lib.concatStringsSep "," (lib.mapAttrsToList (name: value: "${name}:${value}") colors);
in
{
  programs.fzf = {
    fuzzyCompletion = true;
    keybindings = true;
  };
  environment.variables = {
    FZF_DEFAULT_COMMAND = "${fd} --type f";
    FZF_CTRL_T_COMMAND = "${fd} --type f";
    FZF_ALT_C_COMMAND = "${fd} --type d";
    FZF_DEFAULT_OPTS = lib.concatStringsSep " " [
      "--height=40%"
      "--layout=reverse"
      "--border"
      "--inline-info"
      "--ansi"
      "--bind=ctrl-j:down,ctrl-k:up,ctrl-u:half-page-up,ctrl-d:half-page-down,ctrl-a:toggle-all"
      "--color ${palette}"
    ];
    FZF_CTRL_T_OPTS = lib.concatStringsSep " " [
      "--prompt='Files > '"
      "--preview='${lib.getExe pkgs.bat} --style=numbers --color=always {}'"
      "--preview-window=up:50%:wrap"
    ];
    FZF_CTRL_R_OPTS = lib.concatStringsSep " " [
      "--height=50%"
      "--prompt='History > '"
      "--exact"
      "--no-sort"
      "--bind=ctrl-r:toggle-sort"
      "--header='Ctrl-R: toggle sort'"
      "--preview='echo {2..}'"
      "--preview-window=up:3:wrap"
    ];
  };
}
