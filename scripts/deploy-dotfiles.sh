#!/usr/bin/env bash
# scripts/deploy-dotfiles.sh — simula o despliega los paquetes Stow en $HOME.
#
# Por defecto solo simula. Para modificar el sistema hay que pasar --apply.
# Reglas de seguridad:
#   * Nunca usa `stow --adopt`.
#   * Los archivos reales o enlaces ajenos que generen conflicto se mueven a
#     ~/.dotfiles-backup/<timestamp>/ (nunca se borran).
#   * `hypr` es opcional y solo se incluye con --with-hypr.
#   * `git/delta.gitconfig` solo se incluye si el binario `delta` existe.
#   * Si falta ~/.config/ghostty/themes/dankcolors, instala el respaldo
#     versionado assets/ghostty/dankcolors sin sobrescribir un tema local.
#   * El paquete legado `opencode/` de la raíz nunca se despliega.

# shellcheck disable=SC1091
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/lib.sh"
export DRY_RUN ASSUME_YES

usage() {
    cat <<'EOF'
Uso: scripts/deploy-dotfiles.sh [opciones]

Por defecto simula los cambios sin tocar el sistema. Pasá --apply para
respaldar conflictos y crear los enlaces reales.

Opciones:
  --apply          Aplicar el despliegue real (mueve conflictos y ejecuta Stow).
  --dry-run        Forzar simulación (equivale al comportamiento por defecto).
  --yes, -y        No preguntar antes de mover conflictos al backup.
  --with-hypr      Incluir el paquete opcional `hypr` (bindings de Hyprland).
  --backup-only    Solo detectar y respaldar conflictos; no ejecuta Stow.
  -h, --help       Mostrar esta ayuda.

Paquetes desplegados: `home` -> $HOME y `.config` -> ~/.config con enlaces
individuales (--no-folding). Dentro de `.config`, `hypr/` se omite salvo
--with-hypr y `git/delta.gitconfig` se omite si `delta` no está instalado.
Si falta ~/.config/ghostty/themes/dankcolors, instala el respaldo versionado
sin sobrescribir un tema local existente.
El paquete legado `opencode/` no se despliega. No se modifica el shell de login.
EOF
}

APPLY=0
WITH_HYPR=0
BACKUP_ONLY=0

while (($#)); do
    case "$1" in
        --apply) APPLY=1 ;;
        --dry-run) APPLY=0 ;;
        --yes|-y) ASSUME_YES=1 ;;
        --with-hypr) WITH_HYPR=1 ;;
        --backup-only) BACKUP_ONLY=1 ;;
        -h|--help) usage; exit 0 ;;
        *) die "Opción desconocida: $1" ;;
    esac
    shift
done

DRY_RUN=$(( APPLY ? 0 : 1 ))
export DRY_RUN

install_ghostty_fallback() {
    local asset="$REPO_ROOT/assets/ghostty/dankcolors"
    local theme="$HOME/.config/ghostty/themes/dankcolors"

    [[ -f "$asset" ]] || die "Falta el tema de respaldo de Ghostty: ${asset#"$REPO_ROOT"/}"
    if [[ -e "$theme" || -L "$theme" ]]; then
        info "Tema local de Ghostty presente; se preserva ${theme/#$HOME/~}."
        return 0
    fi
    if (( DRY_RUN )); then
        info "Simulación: se instalaría ${theme/#$HOME/~} desde ${asset#"$REPO_ROOT"/}."
        return 0
    fi
    install -Dm644 -- "$asset" "$theme" ||
        die "No se pudo instalar el tema de respaldo de Ghostty en ${theme/#$HOME/~}."
    info "Tema de respaldo de Ghostty instalado en ${theme/#$HOME/~} (fuera de Stow)."
}

main() {
    if ! have stow; then
        if (( APPLY )); then
            die "stow no está instalado; ejecutá: sudo pacman -S stow"
        fi
        warn "stow no está instalado; se mostrará solo la simulación textual."
    fi

    local -a packages=(home .config)
    local pkg deploy_hypr=0

    if (( WITH_HYPR )); then
        deploy_hypr=1
    else
        info "hypr es opcional; se omite (usá --with-hypr para incluirlo)."
    fi

    if ! have delta; then
        info "delta no está instalado; se omite el opcional git/delta.gitconfig."
    fi

    local -a ignore=()
    mapfile -t ignore < <(stow_ignore_args "$deploy_hypr")

    for pkg in "${packages[@]}"; do
        [[ -d "$REPO_ROOT/$pkg" ]] || die "Falta el directorio del paquete Stow: $pkg"
    done

    local -a conflicts=()
    local file rel target resolved expected base

    for pkg in "${packages[@]}"; do
        if [[ "$pkg" == home ]]; then
            base="$HOME"
        else
            base="$HOME/.config"
        fi
        while IFS= read -r -d '' file; do
            rel="${file#"$REPO_ROOT/$pkg"/}"
            target="$base/$rel"

            # Reproducir las exclusiones de Stow para no reportar como conflicto
            # archivos que no se van a desplegar.
            if [[ "$pkg" == .config ]]; then
                if (( ! deploy_hypr )) && [[ "$rel" == hypr || "$rel" == hypr/* ]]; then
                    continue
                fi
                if ! have delta && [[ "$rel" == git/delta.gitconfig ]]; then
                    continue
                fi
            fi

            if [[ -L "$target" ]]; then
                resolved="$(readlink -f -- "$target" || true)"
                expected="$(readlink -f -- "$file" || true)"
                if [[ "$resolved" == "$expected" ]]; then
                    continue
                fi
                conflicts+=("$target")
            elif [[ -e "$target" ]]; then
                resolved="$(readlink -f -- "$target" || true)"
                expected="$(readlink -f -- "$file" || true)"
                if [[ "$resolved" == "$expected" ]]; then
                    warn "Se omite ${target/#$HOME/~}: llega al repo mediante un directorio enlazado; ejecutá 'stow -D' del paquete anterior primero."
                    continue
                fi
                conflicts+=("$target")
            fi
        done < <(find "$REPO_ROOT/$pkg" -type f -print0)
    done

    if ((${#conflicts[@]})); then
        log "Archivos o enlaces existentes que entrarían en conflicto con Stow:"
        local item
        for item in "${conflicts[@]}"; do
            info "${item/#$HOME/~}"
        done

        if (( DRY_RUN )); then
            info "Simulación: en una aplicación real se moverían a $BACKUP_ROOT/<timestamp>/."
        else
            confirm "¿Mover ${#conflicts[@]} archivo(s) en conflicto al backup y continuar?" ||
                die "Cancelado; no se modificó nada."
        fi

        local stamp backup_dir dest checksum
        stamp="$(timestamp)"
        backup_dir="$BACKUP_ROOT/$stamp"
        if [[ -e "$backup_dir" ]]; then
            backup_dir="$BACKUP_ROOT/$stamp-$$"
        fi

        if (( DRY_RUN )); then
            info "Simulación: se crearía $backup_dir."
        else
            ( umask 077; mkdir -p -- "$backup_dir" ) || die "No se pudo crear el backup: $backup_dir"
            chmod 700 "$backup_dir"
            : >"$backup_dir/manifest.txt"
            for item in "${conflicts[@]}"; do
                rel="${item#"$HOME"/}"
                dest="$backup_dir/$rel"
                mkdir -p -- "$(dirname -- "$dest")"
                mv -- "$item" "$dest"
                printf '%s -> %s\n' "$item" "$dest" >>"$backup_dir/manifest.txt"
                info "Movido ${item/#$HOME/~} a ${dest/#$HOME/~}"
            done
            (
                cd -- "$backup_dir" || exit 1
                find . -type f ! -name manifest.txt ! -name manifest.sha256 -print0 | sort -z |
                    xargs -0 -r sha256sum >manifest.sha256
                sha256sum -c manifest.sha256 >/dev/null
            ) || die "No se pudo verificar el manifiesto SHA-256 del backup: $backup_dir"
            ln -sfn -- "$backup_dir" "$BACKUP_ROOT/LATEST"
            info "Backup: $backup_dir"
        fi
    else
        info "No se encontraron conflictos."
    fi

    if (( BACKUP_ONLY )); then
        log "Paso de respaldo de conflictos finalizado."
        return 0
    fi

    log "Paquetes Stow: home -> $HOME, .config -> $HOME/.config"
    cd -- "$REPO_ROOT" || die "No se pudo entrar al repositorio: $REPO_ROOT"

    local rc=0
    if ! have stow; then
        info "Simulación: se ejecutaría stow -v -t \"$HOME\" home"
        info "Simulación: se ejecutaría stow -v ${ignore[*]} -t \"$HOME/.config\" .config"
        install_ghostty_fallback
        log "Paso de despliegue finalizado (solo simulación)."
        return 0
    fi

    if (( DRY_RUN )); then
        local out_home out_config
        out_home="$(stow -n -v -t "$HOME" home 2>&1)" || rc=$?
        out_config=""
        if [[ -d "$HOME/.config" ]]; then
            out_config="$(stow -n -v "${ignore[@]}" -t "$HOME/.config" .config 2>&1)" || rc=$?
        else
            info "Simulación: $HOME/.config no existe; se crearía antes de enlazar .config."
        fi
        [[ -n "$out_home" ]] && printf '%s\n' "$out_home"
        [[ -n "$out_config" ]] && printf '%s\n' "$out_config"
        if (( rc != 0 )); then
            if ((${#conflicts[@]})); then
                info "La simulación de Stow se detuvo en los conflictos listados; --apply los respalda antes."
            else
                die "La simulación de Stow falló; revisá la salida anterior."
            fi
        fi
    else
        mkdir -p -- "$HOME/.config" || die "No se pudo crear $HOME/.config"
        stow -v -t "$HOME" home || die "Stow falló para home; revisá la salida anterior."
        stow -v "${ignore[@]}" -t "$HOME/.config" .config || die "Stow falló para .config; revisá la salida anterior."
    fi

    install_ghostty_fallback

    info "hypr/delta se omitieron salvo que estuvieran habilitados. No se tocó el shell de login."
    log "Paso de despliegue finalizado."
}

main "$@"
