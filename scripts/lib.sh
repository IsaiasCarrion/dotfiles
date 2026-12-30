#!/usr/bin/env bash
# scripts/lib.sh — helpers compartidos por los scripts de bootstrap.
# Se carga con source; nunca se ejecuta directamente.

set -Eeuo pipefail

# shellcheck disable=SC2034 # consumido por los scripts que cargan esta librería
REPO_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC2034
BACKUP_ROOT="${DOTFILES_BACKUP_ROOT:-$HOME/.dotfiles-backup}"
DRY_RUN="${DRY_RUN:-0}"
ASSUME_YES="${ASSUME_YES:-0}"

# El despliegue enlaza en ~/.local/bin; dejarlo disponible también en el bootstrap.
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) PATH="$HOME/.local/bin:$PATH" ;;
esac
export PATH

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
info() { printf '    %s\n' "$*"; }
warn() { printf '\033[1;33maviso:\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }

have() { command -v "$1" >/dev/null 2>&1; }

# Diseño Stow canónico: el paquete `home` apunta a $HOME y el paquete `.config`
# apunta a $HOME/.config. `hypr` es opcional y solo se incluye con --with-hypr;
# `git/delta.gitconfig` solo se enlaza cuando `delta` está instalado.
# Patrones anclados validados con GNU Stow 2.4.1.
stow_ignore_args() {
    local deploy_hypr="${1:-0}"
    if (( ! deploy_hypr )); then
        printf '%s\n' '--ignore=^hypr($|/)'
    fi
    if ! have delta; then
        printf '%s\n' '--ignore=^git/delta\.gitconfig$'
    fi
}

# Ejecutar un comando, o mostrarlo cuando DRY_RUN está activo.
run() {
    if (( DRY_RUN )); then
        printf '[simulación]'
        printf ' %q' "$@"
        printf '\n'
        return 0
    fi
    "$@"
}

# Ejecutar con sudo cuando haga falta (y nunca como root dentro de root).
sudo_run() {
    if (( DRY_RUN )); then
        printf '[simulación]'
        printf ' %q' sudo "$@"
        printf '\n'
        return 0
    fi
    if (( EUID == 0 )); then
        "$@"
    else
        have sudo || die "sudo es necesario para este paso: $*"
        sudo "$@"
    fi
}

# Pedir confirmación salvo que se haya pasado --yes.
confirm() {
    local prompt="$1" answer
    # Una simulación nunca debe bloquearse esperando entrada.
    if (( ASSUME_YES || DRY_RUN )); then
        return 0
    fi
    [[ -t 0 ]] || die "Shell no interactiva; repetí con --yes para continuar."
    read -r -p "$prompt [s/N]: " answer || return 1
    [[ "$answer" =~ ^([sS]|si|sí|SI|SÍ|yes|YES)$ ]]
}

timestamp() { date +%Y%m%d-%H%M%S; }

os_release_field() {
    local field="$1" file="${DOTFILES_OS_RELEASE:-/etc/os-release}"
    [[ -r "$file" ]] || return 1
    # shellcheck disable=SC1090 # $file es una ruta os-release entregada por el llamador
    ( set +u; . "$file"; printf '%s' "${!field:-}" )
}

# Aceptar Arch Linux y cualquier distribución compatible con Arch.
require_arch() {
    local id id_like
    id="$(os_release_field ID || true)"
    id_like="$(os_release_field ID_LIKE || true)"

    case "$id" in
        arch|cachyos|endeavouros|manjaro|garuda) ;;
        *)
            case " $id_like " in
                *" arch "*) ;;
                *) die "Este bootstrap apunta a Arch Linux o derivados (ID='${id:-desconocido}')." ;;
            esac
            ;;
    esac

    have pacman || die "No se encontró pacman; el sistema no es compatible con Arch."
}

require_cmd() {
    have "$1" || die "Falta el comando requerido: $1"
}

# Leer un manifiesto: quitar comentarios, espacios extremos y líneas vacías.
manifest_packages() {
    local file="$1"
    [[ -r "$file" ]] || die "Falta el manifiesto: $file"
    sed -E 's/[[:space:]]*#.*$//' "$file" | tr -d '\r' | awk 'NF'
}

pkg_installed() { pacman -Qq -- "$1" >/dev/null 2>&1; }
pkg_available() { pacman -Si -- "$1" >/dev/null 2>&1; }

# Una herramienta está satisfecha cuando su comando se puede ejecutar, venga de
# pacman, de un gestor de versiones o de ~/.local/bin.
tool_available() { have "$1"; }

# Devolver el helper de AUR disponible, si existe. Nunca instala uno.
aur_helper() {
    local helper
    for helper in paru yay; do
        if have "$helper"; then
            printf '%s\n' "$helper"
            return 0
        fi
    done
    return 1
}
