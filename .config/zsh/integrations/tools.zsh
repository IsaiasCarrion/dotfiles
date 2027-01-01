# Integraciones opcionales. Si falta una herramienta, el shell sigue funcionando.

if (( $+commands[zoxide] )); then
  if _zoxide_init="$(zoxide init zsh 2>/dev/null)"; then
    eval "$_zoxide_init"
  fi
  unset _zoxide_init
fi

# fzf's key bindings call `zle -N`, which fails when Zsh has no terminal
# (for example `zsh -ic` inside a test harness). Only load them with a TTY.
if (( $+commands[fzf] )) && [[ -t 0 ]]; then
  [[ -r /usr/share/fzf/key-bindings.zsh ]] &&
    source /usr/share/fzf/key-bindings.zsh
  [[ -r /usr/share/fzf/completion.zsh ]] &&
    source /usr/share/fzf/completion.zsh
fi

if (( $+commands[mise] )); then
  if _mise_init="$(mise activate zsh 2>/dev/null)"; then
    eval "$_mise_init"
  fi
  unset _mise_init
fi

if (( $+commands[bat] )); then
  export BAT_THEME="${BAT_THEME:-ansi}"
fi

# Plugins de Zsh instalados como paquetes del sistema. Son opcionales: si no
# existen, el shell sigue funcionando. zsh-syntax-highlighting se carga al
# final para envolver los widgets ya registrados.
if [[ -r /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

if [[ -r /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi
