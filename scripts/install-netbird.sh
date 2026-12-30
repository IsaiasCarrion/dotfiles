#!/usr/bin/env bash
# scripts/install-netbird.sh — módulo opcional del cliente NetBird.
#
# NetBird no está en los repositorios oficiales de Arch; proviene del AUR.
# El script comprueba paru o yay y nunca instala un helper de AUR por su cuenta.
# No maneja login ni setup keys: unirse a una red queda en manos del usuario.

# shellcheck disable=SC1091
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/lib.sh"
export DRY_RUN ASSUME_YES

usage() {
    cat <<'EOF'
Uso: scripts/install-netbird.sh [opciones]

Opciones:
  --dry-run   Mostrar qué se instalaría; no modificar nada.
  --update    Actualizar una instalación existente de NetBird.
  -h, --help  Mostrar esta ayuda.

Requiere paru o yay (AUR). Nunca ejecuta "netbird up" ni maneja setup keys.
EOF
}

FORCE_UPDATE=0

while (($#)); do
    case "$1" in
        --dry-run) DRY_RUN=1 ;;
        --update) FORCE_UPDATE=1 ;;
        -h|--help) usage; exit 0 ;;
        *) die "Opción desconocida: $1" ;;
    esac
    shift
done

main() {
    require_arch

    local helper
    helper="$(aur_helper)" || {
        die "NetBird solo está disponible en el AUR. Instalá paru o yay primero, o instalá NetBird manualmente."
    }

    if have netbird; then
        info "NetBird ya está instalado: $(netbird version 2>/dev/null | head -n1)"
        if (( FORCE_UPDATE )); then
            log "Actualizando NetBird con $helper."
            run "$helper" -S netbird
        else
            info "Ejecutá con --update para actualizar."
        fi
        info "Unite a una red manualmente con: sudo netbird up"
        return 0
    fi

    log "Instalando NetBird desde el AUR con $helper."
    if ! run "$helper" -S --needed netbird; then
        die "El helper de AUR falló al instalar NetBird."
    fi

    info "NetBird no se une a una red automáticamente."
    info "Unite manualmente con: sudo netbird up (o --setup-key, a cargo del usuario)."
}

main "$@"
