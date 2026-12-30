#!/usr/bin/env bash
# scripts/install-graphify.sh — skill/CLI opcional de Graphify.
#
# Instala el paquete fijado de PyPI con uv (preferido) o pipx y, si se pide, lo
# integra en un proyecto. Nunca edita el AGENTS.md global: la integración con
# OpenCode escribe instrucciones del proyecto, por lo que se activa por proyecto.

# shellcheck disable=SC1091
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

GRAPHIFY_VERSION="0.9.103"
CONFIGURE_DIR=""

usage() {
    cat <<'EOF'
Uso: scripts/install-graphify.sh [opciones]

Opciones:
  --dry-run             Mostrar qué se instalaría; no modificar nada.
  --version <version>   Reemplazar la versión fijada de graphifyy (por defecto: 0.9.103).
  --configure <dir>     Ejecutar `graphify install --platform opencode` en <dir>.
  -h, --help            Mostrar esta ayuda.

Instalar la herramienta globalmente y configurarla solo en los proyectos donde
un grafo de conocimiento aporte valor real.
EOF
}

while (($#)); do
    case "$1" in
        --dry-run) DRY_RUN=1 ;;
        --version)
            [[ -n "${2:-}" ]] || die "--version necesita un valor."
            GRAPHIFY_VERSION="$2"
            shift
            ;;
        --configure)
            [[ -n "${2:-}" ]] || die "--configure necesita un directorio."
            CONFIGURE_DIR="$2"
            shift
            ;;
        -h|--help) usage; exit 0 ;;
        *) die "Opción desconocida: $1" ;;
    esac
    shift
done

main() {
    if (( DRY_RUN )); then
        if have uv; then
            info "[simulación] uv tool install graphifyy==$GRAPHIFY_VERSION"
        elif have pipx; then
            info "[simulación] pipx install graphifyy==$GRAPHIFY_VERSION"
        else
            info "Simulación: falta uv/pipx; instalá uv con: sudo pacman -S uv"
        fi
        if [[ -n "$CONFIGURE_DIR" ]]; then
            info "[simulación] (cd $CONFIGURE_DIR && graphify install --platform opencode)"
        else
            info "Después de instalar: cd /ruta/al/proyecto && graphify install --platform opencode"
        fi
        return 0
    fi

    if have uv; then
        log "Instalando graphifyy==$GRAPHIFY_VERSION con uv."
        run uv tool install "graphifyy==$GRAPHIFY_VERSION"
    elif have pipx; then
        log "Instalando graphifyy==$GRAPHIFY_VERSION con pipx."
        run pipx install "graphifyy==$GRAPHIFY_VERSION"
    else
        die "Se requiere uv o pipx. Instalalo primero: sudo pacman -S uv"
    fi

    if [[ -n "$CONFIGURE_DIR" ]]; then
        [[ -d "$CONFIGURE_DIR" ]] || die "No es un directorio: $CONFIGURE_DIR"
        log "Configurando Graphify para OpenCode en $CONFIGURE_DIR"
        ( cd -- "$CONFIGURE_DIR" && run graphify install --platform opencode )
    else
        info "Graphify instalado. Para habilitarlo en un proyecto:"
        info "  cd /ruta/al/proyecto && graphify install --platform opencode"
    fi
}

main "$@"
