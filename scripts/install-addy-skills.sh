#!/usr/bin/env bash
# scripts/install-addy-skills.sh — skills opcionales de Addy, con versión fijada.
# Requiere git (packages/base.txt) y Arch Linux o derivado.
#
# Instala un subconjunto curado (por defecto) o todas las skills de
# https://github.com/addyosmani/agent-skills en el directorio global de skills
# de OpenCode. Las skills se anuncian por nombre y descripción, así que el
# paquete completo consume poco contexto; el conjunto curado mantiene la lista
# más breve.
#
# Commit fijado: mantener sincronizado con docs/opencode.md.

# shellcheck disable=SC1091
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

ADDY_REPO="https://github.com/addyosmani/agent-skills.git"
ADDY_COMMIT="301b02b12bff98e4688e6984af6556802322bbde"
SKILLS_DIR="$HOME/.config/opencode/skills"
REFS_DIR="$HOME/.config/opencode/references"
MANIFEST="$SKILLS_DIR/.addy-skills"

CURATED=(
    spec-driven-development
    planning-and-task-breakdown
    incremental-implementation
    test-driven-development
    debugging-and-error-recovery
    code-review-and-quality
    code-simplification
    frontend-ui-engineering
    git-workflow-and-versioning
    security-and-hardening
)

usage() {
    cat <<'EOF'
Uso: scripts/install-addy-skills.sh [opciones]

Opciones:
  --dry-run          Mostrar qué se copiaría; no modificar nada.
  --yes, -y          No preguntar antes de reemplazar skills instaladas por este script.
  --all              Instalar todas las skills del repositorio fijado.
  --skill <id>       Instalar una skill adicional (repetible).
  --list             Clonar el commit fijado y listar las skills disponibles.
  -h, --help         Mostrar esta ayuda.

El commit fijado se actualiza manualmente después de revisar los cambios
upstream. Este script nunca toca ~/.config/opencode/AGENTS.md.
EOF
}

DRY_RUN=0
ASSUME_YES=0
INSTALL_ALL=0
LIST_ONLY=0
EXTRA=()

while (($#)); do
    case "$1" in
        --dry-run) DRY_RUN=1 ;;
        --yes|-y) ASSUME_YES=1 ;;
        --all) INSTALL_ALL=1 ;;
        --skill)
            [[ -n "${2:-}" ]] || die "--skill necesita un ID."
            EXTRA+=("$2")
            shift
            ;;
        --list) LIST_ONLY=1 ;;
        -h|--help) usage; exit 0 ;;
        *) die "Opción desconocida: $1" ;;
    esac
    shift
done

tmp=""
cleanup() { if [[ -n "$tmp" ]]; then rm -rf -- "$tmp"; fi; }
trap cleanup EXIT

clone_pin() {
    tmp="$(mktemp -d)"
    log "Clonando skills de Addy en $ADDY_COMMIT"
    run git clone --filter=blob:none --no-checkout "$ADDY_REPO" "$tmp/repo"
    if (( DRY_RUN )); then
        return 0
    fi
    git -C "$tmp/repo" fetch --depth 1 origin "$ADDY_COMMIT"
    git -C "$tmp/repo" checkout --detach FETCH_HEAD
}

main() {
    require_cmd git
    clone_pin

    if (( DRY_RUN )); then
        info "Simulación: se instalaría desde $ADDY_REPO en $ADDY_COMMIT."
        info "Curadas: ${CURATED[*]}"
        if (( INSTALL_ALL )); then
            info "Se solicitaron todas las skills."
        fi
        return 0
    fi

    local repo="$tmp/repo"
    local -a available=()
    mapfile -t available < <(find "$repo/skills" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort)

    if (( LIST_ONLY )); then
        printf '%s\n' "${available[@]}"
        return 0
    fi

    local -a selected=("${CURATED[@]}" "${EXTRA[@]}")
    if (( INSTALL_ALL )); then
        selected=("${available[@]}")
    fi

    # Quitar duplicados conservando el orden.
    local -a unique=()
    local skill
    for skill in "${selected[@]}"; do
        [[ " ${unique[*]} " == *" $skill "* ]] || unique+=("$skill")
    done

    if ((${#unique[@]} == 0)); then
        die "No se seleccionó ninguna skill."
    fi

    for skill in "${unique[@]}"; do
        [[ -f "$repo/skills/$skill/SKILL.md" ]] || die "Skill no encontrada en el commit fijado: $skill"
    done

    mkdir -p -- "$SKILLS_DIR" "$REFS_DIR"

    # Quitar solo directorios instalados previamente por este script.
    if [[ -f "$MANIFEST" ]]; then
        local old
        while IFS= read -r old; do
            [[ -n "$old" ]] || continue
            if [[ " ${unique[*]} " == *" $old "* ]]; then
                continue
            fi
            local stale="$SKILLS_DIR/$old"
            if [[ -d "$stale" ]]; then
                rm -rf -- "$stale"
            fi
        done <"$MANIFEST"
    fi

    if ! (( ASSUME_YES )); then
        log "Instalando ${#unique[@]} skill(s) en ${SKILLS_DIR/#$HOME/~}:"
        info "${unique[*]}"
        confirm "¿Continuar?" || die "Cancelado; no se modificó nada."
    fi

    for skill in "${unique[@]}"; do
        rm -rf -- "${SKILLS_DIR:?}/$skill"
        cp -a -- "$repo/skills/$skill" "$SKILLS_DIR/$skill"
    done

    # Las skills referencian ../../references; conservar los archivos compartidos.
    cp -a -- "$repo/references/." "$REFS_DIR/"

    printf '%s\n' "${unique[@]}" >"$MANIFEST"
    log "Se instalaron ${#unique[@]} skill(s) de Addy."
    info "Actualizá el commit fijado en scripts/install-addy-skills.sh tras revisar upstream."
}

main "$@"
