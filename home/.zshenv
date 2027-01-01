# ~/.zshenv — entorno para todos los shells Zsh.
# Seguro en shells no interactivos: sin compinit, prompt, plugins ni salida.
# No carga archivos de escritorio ni frameworks.

export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"

# PATH idempotente: typeset -U conserva la primera aparición y evita duplicados.
typeset -U path
for _zsh_dir in \
  "$HOME/.local/bin" \
  "$HOME/.opencode/bin" \
  "$HOME/.cargo/bin" \
  "$HOME/go/bin" \
  "${MISE_DATA_DIR:-$HOME/.local/share/mise}/shims" \
  "$HOME/.lmstudio/bin"; do
  [[ -d "$_zsh_dir" ]] && path=("$_zsh_dir" "${path[@]}")
done

# Un shell de login Zsh no lee /etc/profile: asegurar los directorios del sistema.
for _zsh_dir in /usr/local/sbin /usr/local/bin /usr/sbin /usr/bin /sbin /bin; do
  [[ -d "$_zsh_dir" ]] && path+=("$_zsh_dir")
done
unset _zsh_dir
export PATH

# Zsh tampoco lee /etc/locale.conf por sí solo.
if [[ -z ${LANG:-} && -r /etc/locale.conf ]]; then
  source /etc/locale.conf
fi
export LANG="${LANG:-C.UTF-8}"

if [[ -z ${EDITOR:-} ]]; then
  if (( $+commands[nvim] )); then
    EDITOR=nvim
  elif (( $+commands[vim] )); then
    EDITOR=vim
  else
    EDITOR=vi
  fi
fi
export EDITOR
export VISUAL="${VISUAL:-$EDITOR}"

if [[ -z ${PAGER:-} ]]; then
  if (( $+commands[less] )); then
    PAGER=less
  else
    PAGER=more
  fi
fi
export PAGER
