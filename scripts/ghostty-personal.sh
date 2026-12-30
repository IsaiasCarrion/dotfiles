#!/usr/bin/env bash
# scripts/ghostty-personal.sh — aplica preferencias personales a un archivo
# local de Ghostty (por defecto ~/.config/ghostty/config).
#
# La configuración canónica y versionada es .config/ghostty/config.ghostty y se
# despliega como enlace con Stow. Este script auxiliar no la reemplaza: agrega o
# actualiza un bloque marcado con preferencias sin claves de tema ni color en un
# archivo local que no sea un enlace al repositorio.
#
# No lo ejecuta bootstrap.sh. Rechaza claves de tema/color y nunca maneja temas
# generados por otras herramientas.

# shellcheck disable=SC1091
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/lib.sh"
export DRY_RUN ASSUME_YES

START_MARK='# >>> dotfiles: preferencias personales >>>'
END_MARK='# <<< dotfiles: preferencias personales <<<'

usage() {
    cat <<'EOF'
Uso: scripts/ghostty-personal.sh [opciones]

Opciones:
  --dry-run   Mostrar el diff resultante sin modificar nada.
  --yes, -y   No preguntar antes de editar el archivo de Ghostty.
  --remove    Quitar el bloque de preferencias personales.
  -h, --help  Mostrar esta ayuda.

Por defecto edita ~/.config/ghostty/config. Para usar otro archivo local,
definí GHOSTTY_CONFIG=/ruta/al/archivo.
EOF
}

REMOVE=0

while (($#)); do
    case "$1" in
        --dry-run) DRY_RUN=1 ;;
        --yes|-y) ASSUME_YES=1 ;;
        --remove) REMOVE=1 ;;
        -h|--help) usage; exit 0 ;;
        *) die "Opción desconocida: $1" ;;
    esac
    shift
done

FRAGMENT="$REPO_ROOT/.config/ghostty/personal.conf"
CONFIG="${GHOSTTY_CONFIG:-$HOME/.config/ghostty/config}"
TMPFILE=""

# Claves reservadas al tema: este script se niega a administrarlas.
FORBIDDEN_RE='^[[:space:]]*(background|foreground|palette|cursor-color|selection-background|selection-foreground|theme|window-theme|background-opacity|background-blur|background-blur-radius|unfocused-split-fill|unfocused-split-opacity)[[:space:]]*='

main() {
    [[ -f "$CONFIG" ]] || die "Falta $CONFIG. Creá el archivo local o definí GHOSTTY_CONFIG."
    if [[ -L "$CONFIG" ]]; then
        die "$CONFIG es un enlace simbólico; este script solo edita archivos locales."
    fi

    if (( ! REMOVE )); then
        [[ -r "$FRAGMENT" ]] || die "Falta el fragmento de preferencias: $FRAGMENT"
        if grep -Eq "$FORBIDDEN_RE" "$FRAGMENT"; then
            die "El fragmento personal contiene claves de tema o color. Corregilo antes de aplicar."
        fi
    fi

    local current filtered desired
    current="$(cat -- "$CONFIG")"

    filtered="$(
        printf '%s\n' "$current" | awk -v s="$START_MARK" -v e="$END_MARK" '
            $0 == s { skip = 1; next }
            $0 == e { skip = 0; next }
            !skip { print }
        '
    )"

    if (( REMOVE )); then
        desired="$filtered"
    else
        desired="${filtered%$'\n'}"$'\n\n'"$START_MARK"$'\n'"$(cat -- "$FRAGMENT")"$'\n'"$END_MARK"
    fi

    if [[ "$desired" == "$current" ]]; then
        info "Ghostty ya tiene las preferencias personales actuales; no hay nada que hacer."
        return 0
    fi

    TMPFILE="$(mktemp "${TMPDIR:-/tmp}/ghostty-config.XXXXXX")"
    trap 'rm -f -- "${TMPFILE:-}"' EXIT
    printf '%s\n' "$desired" >"$TMPFILE"

    if (( DRY_RUN )); then
        printf '[simulación] diff -u %q %q\n' "$CONFIG" "$TMPFILE"
        diff -u --label "$CONFIG" --label "$CONFIG (propuesto)" "$CONFIG" "$TMPFILE" || true
        return 0
    fi

    confirm "¿Actualizar $CONFIG con las preferencias personales de Ghostty?" || die "Cancelado; no se modificó nada."

    local stamp backup_dir
    stamp="$(timestamp)"
    backup_dir="$BACKUP_ROOT/ghostty-${stamp}"
    [[ -e "$backup_dir" ]] && backup_dir="$BACKUP_ROOT/ghostty-${stamp}-$$"

    ( umask 077; mkdir -p -- "$backup_dir" ) || die "No se pudo crear el backup: $backup_dir"
    chmod 700 "$backup_dir"
    cp -a -- "$CONFIG" "$backup_dir/config"
    printf '%s -> %s\n' "$CONFIG" "$backup_dir/config" >"$backup_dir/manifest.txt"
    (
        cd -- "$backup_dir" || exit 1
        sha256sum config >manifest.sha256
        sha256sum -c manifest.sha256 >/dev/null
    ) || die "No se pudo verificar el backup: $backup_dir"
    ln -sfn -- "$backup_dir" "$BACKUP_ROOT/ghostty-LATEST"

    cat -- "$TMPFILE" >"$CONFIG"

    if have ghostty; then
        if ghostty +validate-config --config-file="$CONFIG" >/dev/null 2>&1; then
            info "Configuración de Ghostty válida."
        else
            warn "Ghostty rechazó el resultado; restaurando el backup."
            cp -a -- "$backup_dir/config" "$CONFIG"
            die "Se restauró $CONFIG desde $backup_dir/config."
        fi
    fi

    info "Preferencias personales aplicadas."
    info "Backup: $backup_dir"
}

main "$@"
