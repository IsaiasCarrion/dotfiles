# shellcheck shell=bash
# ~/.bash_profile — perfil de login de Bash (desplegado desde home/).
#
# Bash lee /etc/profile antes que este archivo; acá solo se carga la
# configuración interactiva una vez.

if [[ -r "$HOME/.bashrc" ]]; then
    source "$HOME/.bashrc"
fi

# Added by LM Studio CLI (lms)
if [[ -d "$HOME/.lmstudio/bin" ]]; then
    case ":$PATH:" in
        *":$HOME/.lmstudio/bin:"*) ;;
        *) export PATH="$PATH:$HOME/.lmstudio/bin" ;;
    esac
fi
# End of LM Studio CLI section
