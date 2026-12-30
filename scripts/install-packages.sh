#!/usr/bin/env bash
# scripts/install-packages.sh — instala solo paquetes Arch faltantes.
#
# Lee:
#   packages/base.txt     dependencias de bootstrap/runtime
#   packages/common.txt   herramientas CLI usadas por las configuraciones
#   packages/apps.txt     aplicaciones personales (--no-apps las omite)
#   packages/optional.txt herramientas opcionales (--with-optional)
#
# Idempotente: los paquetes ya instalados se omiten. No actualiza nada de forma
# implícita; si la base de datos está vieja, ejecutá `sudo pacman -Syu` y reintentá.

# shellcheck disable=SC1091
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/lib.sh"
export DRY_RUN ASSUME_YES

usage() {
    cat <<'EOF'
Uso: scripts/install-packages.sh [opciones]

Opciones:
  --dry-run        Mostrar los comandos sin modificar el sistema.
  --yes, -y        No pedir confirmación.
  --with-optional  Instalar también packages/optional.txt
                   (Zed, Go, Rust, Podman, OBS Studio).
  --no-apps        Omitir packages/apps.txt (Ghostty, OpenCode, Obsidian).
  -h, --help       Mostrar esta ayuda.
EOF
}

WITH_OPTIONAL=0
WITH_APPS=1

while (($#)); do
    case "$1" in
        --dry-run) DRY_RUN=1 ;;
        --yes|-y) ASSUME_YES=1 ;;
        --with-optional) WITH_OPTIONAL=1 ;;
        --no-apps) WITH_APPS=0 ;;
        -h|--help) usage; exit 0 ;;
        *) die "Opción desconocida: $1" ;;
    esac
    shift
done

# Leer un manifiesto y agregar los paquetes que todavía no están instalados.
collect_missing() {
    local manifest="$1"
    local -n target="$2"
    local pkg
    while IFS= read -r pkg; do
        [[ -n "$pkg" ]] || continue
        if pkg_installed "$pkg"; then
            continue
        fi
        target+=("$pkg")
    done < <(manifest_packages "$manifest")
}

main() {
    require_arch
    info "Sistema Arch compatible ($(os_release_field PRETTY_NAME || echo desconocido)); solo se instalarán faltantes."

    local -a required=() optional=()
    collect_missing "$REPO_ROOT/packages/base.txt" required
    collect_missing "$REPO_ROOT/packages/common.txt" required
    if (( WITH_APPS )); then
        collect_missing "$REPO_ROOT/packages/apps.txt" required
    fi

    if ((${#required[@]})); then
        local pkg
        for pkg in "${required[@]}"; do
            pkg_available "$pkg" || die "Paquete no disponible en los repositorios oficiales: $pkg"
        done

        log "Instalando ${#required[@]} paquete(s) requerido(s): ${required[*]}"
        if ! sudo_run pacman -S --needed -- "${required[@]}"; then
            die "pacman falló. Si la base de datos está vieja, ejecutá 'sudo pacman -Syu' y reintentá."
        fi
    else
        info "Todos los paquetes requeridos ya están instalados."
    fi

    if (( WITH_OPTIONAL )); then
        local pkg
        while IFS= read -r pkg; do
            [[ -n "$pkg" ]] || continue
            if pkg_installed "$pkg"; then
                continue
            fi
            if pkg_available "$pkg"; then
                optional+=("$pkg")
            else
                warn "Se omite un paquete opcional no disponible en los repositorios oficiales: $pkg"
            fi
        done < <(manifest_packages "$REPO_ROOT/packages/optional.txt")

        if ((${#optional[@]})); then
            log "Instalando ${#optional[@]} paquete(s) opcional(es): ${optional[*]}"
            if ! sudo_run pacman -S --needed -- "${optional[@]}"; then
                die "pacman falló al instalar paquetes opcionales."
            fi
        else
            info "Todos los paquetes opcionales ya están instalados."
        fi
    fi

    log "Paso de paquetes finalizado."
}

main "$@"
