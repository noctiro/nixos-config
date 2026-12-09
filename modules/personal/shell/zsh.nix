{ lib, pkgs, ... }:

{
  imports = [ ./fzf.nix ];

  environment.systemPackages = [ pkgs.bat pkgs.eza (lib.lowPrio pkgs.zsh-completions) ];
  programs.starship.enable = true;
  programs.zoxide.enable = true;

  programs.zsh = {
    enable = true;
    enableGlobalCompInit = false;
    autosuggestions.enable = true;
    histSize = 100000;
    histFile = ''"''${XDG_DATA_HOME:-$HOME/.local/share}/zsh/history"'';
    setOptions = [
      "AUTO_CD"
      "HIST_IGNORE_DUPS"
      "HIST_IGNORE_ALL_DUPS"
      "HIST_EXPIRE_DUPS_FIRST"
      "HIST_SAVE_NO_DUPS"
      "HIST_REDUCE_BLANKS"
      "HIST_VERIFY"
      "SHARE_HISTORY"
      "HIST_FCNTL_LOCK"
      "NO_CLOBBER"
      "CORRECT"
      "GLOB_DOTS"
      "INTERACTIVE_COMMENTS"
    ];
    shellInit = ''
      typeset -U path
      path+=( "$HOME/.local/bin" )
    '';
    shellAliases = {
      eza = "eza --icons auto";
      ls = "eza";
      ll = "eza -ahl";
      la = "eza -a";
      lt = "eza --tree";
      lla = "eza -la";
      ca = "bat";
    };
    promptInit = lib.mkBefore ''
      zstyle ':completion:*' list-colors ''${(s.:.)LS_COLORS}
    '';
    interactiveShellInit = lib.mkMerge [
      (lib.mkBefore ''
        bindkey -e
        zsh_cache_dir="''${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
        mkdir -p "$zsh_cache_dir" "''${HISTFILE:h}"
        autoload -Uz compinit
        compinit -d "$zsh_cache_dir/zcompdump"
        zstyle ':completion:*' menu select
        zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
        zstyle ':completion:*' use-cache on
        zstyle ':completion:*' cache-path "$zsh_cache_dir/zcompcache"
        unset zsh_cache_dir
      '')
      ''
        bindkey '^[[1;5D' backward-word
        bindkey '^[[1;5C' forward-word
        bindkey '^[[H' beginning-of-line
        bindkey '^[[F' end-of-line
        bindkey '^[[3~' delete-char

        _fzf_zoxide() {
          local directory
          directory=$(zoxide query -l | fzf --prompt='Zoxide > ' \
            --preview='eza -1 --color=always --icons -- {}' \
            --preview-window=right:40%) || return 0
          builtin cd -- "$directory" && zle reset-prompt
        }
        zle -N _fzf_zoxide
        bindkey '^O' _fzf_zoxide
      ''
      (lib.mkAfter ''
        source ${pkgs.zsh-fast-syntax-highlighting}/share/zsh/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh
      '')
    ];
  };
}
