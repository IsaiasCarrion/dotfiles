# Completion del sistema: compinit se ejecuta una sola vez por shell.
typeset -g ZSH_COMPINIT_LOADED=${ZSH_COMPINIT_LOADED:-0}

if (( ! $+functions[compdef] )); then
  autoload -Uz compinit
  compinit -d "$ZSH_CACHE_DIR/zcompdump"
  (( ++ZSH_COMPINIT_LOADED ))
fi

zstyle ':completion:*' menu select
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$ZSH_CACHE_DIR/zcompcache"
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' squeeze-slashes true
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'
