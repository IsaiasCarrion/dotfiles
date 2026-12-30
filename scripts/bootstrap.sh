#!/usr/bin/env bash
# scripts/bootstrap.sh — orquestador de bootstrap para Arch Linux.
#
# Por defecto solo simula. Con --apply ejecuta, de forma idempotente:
#   1. instalar paquetes oficiales faltantes (base, CLI y apps personales)
#   2. desplegar los paquetes Stow (respaldando conflictos)
#   3. verificar enlaces, sintaxis, JSONC, aplicaciones y secretos
#
# No administra el escritorio, el gestor de ventanas, el tema ni el shell de
# login; esas configuraciones quedan fuera de este repositorio.

# shellcheck disable=SC1091
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

usage() {
    cat <<'EOF'
Uso: ./bootstrap.sh [opciones]

Por defecto simula todos los pasos sin modificar el sistema.

Opciones:
  --apply          Aplicar los cambios reales.
  --dry-run        Forzar simulación (comportamiento por defecto).
  --yes, -y        Asumir sí para backups y confirmaciones.
  --with-optional  Instalar packages/optional.txt (Zed, Go, Rust, Podman, OBS).
  --with-hypr      Desplegar el paquete opcional `hypr` (bindings de Hyprland).
  --no-packages    Omitir la instalación de paquetes.
  --no-apps        No instalar packages/apps.txt (Ghostty, OpenCode, Obsidian).
  --no-deploy      Omitir el despliegue Stow.
  --no-verify      Omitir la verificación final.
  -h, --help       Mostrar esta ayuda.

Ejemplos:
  ./bootstrap.sh
  ./bootstrap.sh --apply
  ./bootstrap.sh --apply --yes --with-optional
EOF
}

APPLY=0
ASSUME_YES=0
WITH_OPTIONAL=0
WITH_HYPR=0
DO_PACKAGES=1
DO_APPS=1
DO_DEPLOY=1
DO_VERIFY=1

while (($#)); do
    case "$1" in
        --apply) APPLY=1 ;;
        --dry-run) APPLY=0 ;;
        --yes|-y) ASSUME_YES=1 ;;
        --with-optional) WITH_OPTIONAL=1 ;;
        --with-hypr) WITH_HYPR=1 ;;
        --no-packages) DO_PACKAGES=0 ;;
        --no-apps) DO_APPS=0 ;;
        --no-deploy) DO_DEPLOY=0 ;;
        --no-verify) DO_VERIFY=0 ;;
        -h|--help) usage; exit 0 ;;
        *) die "Opción desconocida: $1" ;;
    esac
    shift
done

DRY_RUN=$(( APPLY ? 0 : 1 ))
export DRY_RUN ASSUME_YES

print_plan() {
    log "Bootstrap de dotfiles para Arch Linux"
    info "repositorio: $REPO_ROOT"
    info "sistema:     $(os_release_field PRETTY_NAME || echo desconocido)"
    info "modo:        $([[ "$DRY_RUN" == 1 ]] && echo 'simulación (sin cambios)' || echo 'aplicación')"
    if (( WITH_OPTIONAL )); then
        info "opcionales:  packages/optional.txt"
    fi
    if (( WITH_HYPR )); then
        info "hypr:        incluido (--with-hypr)"
    fi
}

step_packages() {
    local -a args=()
    if (( DRY_RUN )); then args+=(--dry-run); fi
    if (( ASSUME_YES )); then args+=(--yes); fi
    if (( WITH_OPTIONAL )); then args+=(--with-optional); fi
    if (( ! DO_APPS )); then args+=(--no-apps); fi
    "$REPO_ROOT/scripts/install-packages.sh" "${args[@]}"
}

step_deploy() {
    local -a args=()
    if (( DRY_RUN )); then
        args+=(--dry-run)
    else
        args+=(--apply)
    fi
    if (( ASSUME_YES )); then args+=(--yes); fi
    if (( WITH_HYPR )); then args+=(--with-hypr); fi
    "$REPO_ROOT/scripts/deploy-dotfiles.sh" "${args[@]}"
}

step_verify() {
    "$REPO_ROOT/scripts/verify.sh"
}

main() {
    require_arch
    require_cmd bash

    print_plan

    if (( DO_PACKAGES )); then
        log "Paso 1/3: paquetes"
        step_packages
    fi

    if (( DO_DEPLOY )); then
        log "Paso 2/3: despliegue Stow"
        step_deploy
    fi

    if (( DO_VERIFY )); then
        if (( DRY_RUN )); then
            info "Simulación: la verificación se ejecuta después de un despliegue real."
        else
            log "Paso 3/3: verificación"
            step_verify
        fi
    fi

    log "Bootstrap finalizado."
    if (( DO_DEPLOY == 0 )); then
        info "Se omitió el despliegue; ejecutá: ./bootstrap.sh --apply --no-packages"
    fi
    if (( DO_VERIFY == 0 )); then
        info "Se omitió la verificación; ejecutá: ./scripts/verify.sh"
    fi

    if ! have gh; then
        info "GitHub CLI (gh) no está en PATH; instalá github-cli o agregá su ruta."
    elif ! gh auth status >/dev/null 2>&1; then
        info "Siguiente paso: gh auth login"
    fi

    info "Ghostty usa la configuración canónica de .config/ghostty/config.ghostty."
    info "Cerrá y volvé a iniciar sesión solo si cambió algo en el entorno de tu sesión."
}

main "$@"
