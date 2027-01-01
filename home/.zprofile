# ~/.zprofile — solo shells de login.
# .zshenv ya define el entorno; no duplicar PATH ni cargar módulos interactivos.
umask 022

# Hermes Agent command
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac
