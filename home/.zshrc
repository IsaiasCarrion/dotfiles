# ~/.zshrc — solo shells interactivos.
[[ -o interactive ]] || return

ZSH_CONFIG_DIR="${ZSH_CONFIG_DIR:-$HOME/.config/zsh}"
ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
[[ -d $ZSH_CACHE_DIR ]] || mkdir -p -- "$ZSH_CACHE_DIR"

# Las funciones se autoloadean desde este directorio.
fpath=("$ZSH_CONFIG_DIR/functions" "${fpath[@]}")

for _module in options history completion keybindings prompt; do
  [[ -r "$ZSH_CONFIG_DIR/config/$_module.zsh" ]] &&
    source "$ZSH_CONFIG_DIR/config/$_module.zsh"
done

for _module in system navigation git development containers; do
  [[ -r "$ZSH_CONFIG_DIR/aliases/$_module.zsh" ]] &&
    source "$ZSH_CONFIG_DIR/aliases/$_module.zsh"
done

autoload -Uz v mkvenv extract mkpaths gpush
autoload -Uz _uv_run uvi uvu uvf uvs uvti uvr uvl uvux

# ZSH_NO_INTEGRATIONS=1 starts a shell with no optional tool hooks (useful to
# verify that missing binaries never break startup).
if [[ -z ${ZSH_NO_INTEGRATIONS:-} && -r "$ZSH_CONFIG_DIR/integrations/tools.zsh" ]]; then
  source "$ZSH_CONFIG_DIR/integrations/tools.zsh"
fi

[[ -r "$ZSH_CONFIG_DIR/local.zsh" ]] &&
  source "$ZSH_CONFIG_DIR/local.zsh"

unset _module

# Hermes Agent command
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac

# Added by LM Studio CLI (lms)
export PATH="$PATH:$HOME/.lmstudio/bin"
# End of LM Studio CLI section
