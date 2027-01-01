# Solo en shells interactivos; Starship se inicializa una vez y el prompt
# nativo queda como respaldo si el binario no está instalado.
[[ -o interactive ]] || return

if (( $+commands[starship] )); then
  if [[ -z ${STARSHIP_SHELL:-} ]]; then
    if _starship_init="$(starship init zsh 2>/dev/null)"; then
      eval "$_starship_init"
    fi
    unset _starship_init
  fi
else
  PROMPT='%F{blue}%~%f %# '
  RPROMPT='%(?..%F{red}%?%f)'
fi
