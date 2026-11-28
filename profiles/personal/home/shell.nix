{ config, lib, pkgs, ... }:

let
  inherit (lib) escapeShellArg getExe;
  cache = escapeShellArg "${config.xdg.cacheHome}/zsh";
in
{
  home.packages = [ (lib.lowPrio pkgs.zsh-completions) ];
  home.sessionVariables.PNPM_HOME = "${config.xdg.dataHome}/pnpm";
  home.activation.fnmDefault = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run env XDG_DATA_HOME=${escapeShellArg config.xdg.dataHome} ${getExe pkgs.fnm} default system
  '';

  programs.bat.enable = true;
  programs.eza = {
    enable = true;
    enableZshIntegration = true;
    icons = "auto";
  };
  programs.starship = {
    enable = true;
    enableZshIntegration = true;
  };
  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zsh = {
    enable = true;
    dotDir = lib.mkDefault "${config.xdg.configHome}/zsh";
    defaultKeymap = "emacs";
    autocd = true;
    setOptions = [ "HIST_REDUCE_BLANKS" "HIST_VERIFY" "NO_CLOBBER" "CORRECT" "GLOB_DOTS" "INTERACTIVE_COMMENTS" ];
    history = {
      path = "${config.xdg.dataHome}/zsh/history";
      size = 100000;
      ignoreAllDups = true;
      expireDuplicatesFirst = true;
      saveNoDups = true;
    };
    envExtra = ''
      typeset -U path
      path+=( "$HOME/.local/bin" "$HOME/.cargo/bin" "$HOME/.bun/bin" ${escapeShellArg config.home.sessionVariables.PNPM_HOME} )
    '';
    shellAliases = {
      ll = "eza -ahl";
      ca = "bat";
    };
    enableCompletion = true;
    completionInit = ''
      mkdir -p ${cache}
      autoload -Uz compinit
      compinit -d ${cache}/zcompdump
      zstyle ':completion:*' menu select
      zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
      zstyle ':completion:*' list-colors ''${(s.:.)LS_COLORS}
      zstyle ':completion:*' use-cache on
      zstyle ':completion:*' cache-path ${cache}/zcompcache
    '';
    autosuggestion.enable = true;
    plugins = [
      {
        name = "zsh-uv-env";
        src = pkgs.fetchFromGitHub {
          owner = "matthiasha";
          repo = "zsh-uv-env";
          rev = "6a4b901d9874f4c8bd745bba04ebbe4dd6d1a202";
          hash = "sha256-9TCoGjC8mMJLYSEIcOTW1v/KlxH26MvhgVkXSD2vuJY=";
        };
      }
    ];
    initContent = lib.mkMerge [
      ''
        eval "$(${getExe pkgs.fnm} env --use-on-cd --shell zsh)"

        bindkey '^[[1;5D' backward-word
        bindkey '^[[1;5C' forward-word
        bindkey '^[[H' beginning-of-line
        bindkey '^[[F' end-of-line
        bindkey '^[[3~' delete-char

        _fzf_zoxide() {
          local dir
          dir=$(zoxide query -l | fzf --prompt='Zoxide > ' \
            --preview='eza -1 --color=always --icons -- {}' \
            --preview-window=right:40%) || return 0
          builtin cd -- "$dir" && zle reset-prompt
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
