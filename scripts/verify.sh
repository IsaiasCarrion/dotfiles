#!/usr/bin/env bash
# scripts/verify.sh — comprobaciones de solo lectura del repositorio y su despliegue.
#
# Por defecto verifica los enlaces desplegados y el entorno Arch Linux.
# --repo: verifica solo el repositorio (sin enlaces de $HOME ni apps instaladas).
# Nunca modifica archivos.

# Los tildes en mensajes y $ en patrones de grep son literales a propósito.
# shellcheck disable=SC2088,SC2016

# shellcheck disable=SC1091
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

usage() {
    cat <<'EOF'
Uso: scripts/verify.sh [opciones]

Opciones:
  --repo      Verificar solo el repositorio (seguro antes de desplegar).
  -h, --help  Mostrar esta ayuda.
EOF
}

REPO_ONLY=0

while (($#)); do
    case "$1" in
        --repo) REPO_ONLY=1 ;;
        -h|--help) usage; exit 0 ;;
        *) die "Opción desconocida: $1" ;;
    esac
    shift
done

failures=0
skips=0

fail() {
    warn "$*"
    failures=$((failures + 1))
}

skip() {
    info "omitido: $*"
    skips=$((skips + 1))
}

repo_packages() {
    printf '%s\n' home .config
}

check_link() {
    local target="$1" expected="$2" resolved
    if [[ ! -L "$target" ]]; then
        fail "No es un enlace simbólico: ${target/#$HOME/~}"
        return
    fi
    resolved="$(readlink -f -- "$target" || true)"
    if [[ "$resolved" != "$expected" ]]; then
        fail "Destino incorrecto: ${target/#$HOME/~} -> ${resolved:-<roto>}"
        return
    fi
    info "enlace OK: ${target/#$HOME/~}"
}

check_jsonc() {
    local file="$1"
    [[ -f "$file" ]] || {
        fail "Falta el archivo JSONC: ${file/#$HOME/~}"
        return
    }

    if python3 - "$file" <<'PY'
import json
import re
import sys

path = sys.argv[1]
with open(path, encoding="utf-8") as handle:
    source = handle.read()

out = []
i = 0
n = len(source)
in_string = False
escaped = False

while i < n:
    char = source[i]
    if in_string:
        out.append(char)
        if escaped:
            escaped = False
        elif char == "\\":
            escaped = True
        elif char == '"':
            in_string = False
        i += 1
        continue

    if char == '"':
        in_string = True
        out.append(char)
        i += 1
        continue

    if char == "/" and i + 1 < n and source[i + 1] == "/":
        while i < n and source[i] != "\n":
            i += 1
        continue

    if char == "/" and i + 1 < n and source[i + 1] == "*":
        i += 2
        while i + 1 < n and not (source[i] == "*" and source[i + 1] == "/"):
            i += 1
        i += 2
        continue

    out.append(char)
    i += 1

text = "".join(out)
text = re.sub(r",(\s*[}\]])", r"\1", text)
json.loads(text)
PY
    then
        info "JSONC OK: ${file/#$HOME/~}"
    else
        fail "JSONC inválido: ${file/#$HOME/~}"
    fi
}

check_syntax() {
    local file
    if [[ -x "$REPO_ROOT/install" ]]; then
        info "instalador ejecutable: install"
    else
        fail "Falta el instalador ejecutable ./install."
    fi

    for file in \
        "$REPO_ROOT/bootstrap.sh" \
        "$REPO_ROOT/install" \
        "$REPO_ROOT"/scripts/*.sh \
        "$REPO_ROOT/home/.bashrc" \
        "$REPO_ROOT/home/.bash_profile" \
        "$REPO_ROOT/.config/bash/pacman.sh"; do
        if bash -n "$file"; then
            info "sintaxis Bash OK: ${file#"$REPO_ROOT"/}"
        else
            fail "Error de sintaxis Bash: ${file#"$REPO_ROOT"/}"
        fi
    done

    if have zsh; then
        while IFS= read -r -d '' file; do
            if zsh -n "$file"; then
                info "sintaxis Zsh OK: ${file#"$REPO_ROOT"/}"
            else
                fail "Error de sintaxis Zsh: ${file#"$REPO_ROOT"/}"
            fi
        done < <(find "$REPO_ROOT/.config/zsh" -type f -print0)
    else
        skip "zsh no está instalado; no se valida la sintaxis del paquete zsh."
    fi
}

check_stow_structure() {
    local pkg file
    while IFS= read -r pkg; do
        if [[ ! -d "$REPO_ROOT/$pkg" ]]; then
            fail "Falta el directorio del paquete Stow: $pkg"
            continue
        fi
        while IFS= read -r -d '' file; do
            case "$file" in
                *.pre-stow|*.orig|*.bak|*.local|*.pem|*.key|*service.json|*auth.json|*.env)
                    fail "Archivo que no debe versionarse: ${file#"$REPO_ROOT"/}"
                    ;;
            esac
        done < <(find "$REPO_ROOT/$pkg" \( -type f -o -type l \) -print0)
    done < <(repo_packages)

    if grep -q '^--no-folding$' "$REPO_ROOT/.stowrc"; then
        info ".stowrc exige --no-folding."
    else
        fail ".stowrc no usa --no-folding."
    fi
    if grep -q '^--target=\$HOME$' "$REPO_ROOT/.stowrc"; then
        info ".stowrc fija --target=\$HOME para el paquete home."
    else
        fail ".stowrc no fija --target=\$HOME."
    fi
    info "Estructura de paquetes Stow comprobada."
}

check_stow_simulation() {
    if ! have stow; then
        skip "stow no está instalado; no se ejecuta 'stow --simulate'."
        return
    fi

    local home_target config_target output out_home out_config temp="" rc=0
    local deploy_hypr=0
    local -a ignore=()
    mapfile -t ignore < <(stow_ignore_args "$deploy_hypr")

    if (( REPO_ONLY )); then
        temp="$(mktemp -d)"
        home_target="$temp"
        config_target="$temp/.config"
        mkdir -p -- "$config_target"
    else
        home_target="$HOME"
        config_target="$HOME/.config"
    fi

    out_home="$(cd -- "$REPO_ROOT" && stow -n -v -t "$home_target" home 2>&1)" || rc=$?
    out_config="$(cd -- "$REPO_ROOT" && stow -n -v "${ignore[@]}" -t "$config_target" .config 2>&1)" || rc=$?
    output="$(printf '%s\n%s\n' "$out_home" "$out_config")"
    if [[ -n "$temp" ]]; then rm -rf -- "$temp"; fi

    if (( rc != 0 )); then
        fail "Falló la simulación de Stow:"
        printf '%s\n' "$output" >&2
        return
    fi

    output="$(printf '%s\n' "$output" | sed '/^WARNING: in simulation mode so not modifying filesystem\.$/d')"

    if (( REPO_ONLY )); then
        if ! grep -q '^LINK:' <<<"$output"; then
            fail "La simulación de Stow no creó enlaces; revisá .stowrc y el layout de paquetes."
        elif grep -Eq 'existing target|cannot stow|conflict' <<<"$output"; then
            fail "La simulación de Stow informa un conflicto interno:"
            printf '%s\n' "$output" >&2
        else
            info "Simulación Stow limpia en un HOME vacío."
        fi
    elif [[ -n "$output" ]]; then
        fail "La simulación Stow muestra cambios pendientes:"
        printf '%s\n' "$output" >&2
    else
        info "El despliegue Stow está completo y limpio."
    fi
}

check_repo_hygiene() {
    local legacy_pattern hits
    # Construir el patrón por partes para que este archivo no se autodetecte.
    legacy_pattern="om""archy|D""MS|dux""labs|--with-om""archy|is_om""archy"
    hits="$(grep -RInEi --exclude-dir=.git -- "$legacy_pattern" "$REPO_ROOT" 2>/dev/null || true)"
    if [[ -n "$hits" ]]; then
        fail "Quedan referencias heredadas en el repositorio:"
        printf '%s\n' "$hits" | sed "s#^$REPO_ROOT/##" >&2
    else
        info "Sin referencias heredadas en el árbol del repositorio."
    fi
}

check_shell_config() {
    local file="$REPO_ROOT/home/.bashrc" count init

    if grep -qE '^[[:space:]]*(\[\[ -r "\$HOME/\.config/bash/pacman\.sh" \]\]|if \[\[ -r "\$HOME/\.config/bash/pacman\.sh" \]\])' "$file"; then
        info ".bashrc carga el fragmento pacman solo si existe."
    else
        fail ".bashrc no carga condicionalmente ~/.config/bash/pacman.sh."
    fi

    for init in 'starship init bash' 'zoxide init bash' 'fzf --bash'; do
        count="$(grep -cF "$init" "$file" || true)"
        if (( count <= 1 )); then
            info ".bashrc no duplica la inicialización: $init"
        else
            fail ".bashrc inicializa $count veces: $init"
        fi
    done

    if grep -qE '\.bashrc' "$REPO_ROOT/home/.bash_profile"; then
        info ".bash_profile carga .bashrc."
    else
        fail ".bash_profile no carga .bashrc."
    fi
}

check_zsh_config() {
    local hits legacy_pattern

    if [[ ! -d "$REPO_ROOT/.config/zsh" ]]; then
        fail "Falta el directorio .config/zsh."
        return
    fi

    legacy_pattern="om""archy|OM""ARCHY_PATH"
    hits="$(grep -RInE "$legacy_pattern" \
        "$REPO_ROOT/.config/zsh" "$REPO_ROOT/home/.zshrc" \
        "$REPO_ROOT/home/.zshenv" "$REPO_ROOT/home/.zprofile" 2>/dev/null || true)"
    if [[ -n "$hits" ]]; then
        fail "El paquete zsh contiene referencias heredadas; debe ser independiente."
        printf '%s\n' "$hits" >&2
    else
        info "El paquete zsh es independiente del escritorio."
    fi

    hits="$(grep -RInE '/home/[^/]+|/Users/[^/]+' "$REPO_ROOT/.config/zsh" 2>/dev/null || true)"
    if [[ -n "$hits" ]]; then
        fail "El paquete zsh contiene un directorio home fijo."
        printf '%s\n' "$hits" >&2
    else
        info "El paquete zsh no contiene rutas home fijas."
    fi

    if grep -qE '^[[:space:]]*[^#[:space:]].*compinit' "$REPO_ROOT/home/.zshenv"; then
        fail "compinit no debe ejecutarse desde .zshenv."
    else
        info ".zshenv mantiene compinit fuera de shells no interactivos."
    fi

    local module
    for module in options history completion keybindings prompt; do
        if [[ -r "$REPO_ROOT/.config/zsh/config/$module.zsh" ]]; then
            info "módulo zsh presente: config/$module.zsh"
        else
            fail "Falta el módulo zsh: config/$module.zsh"
        fi
    done
}

check_portability() {
    local path dir hits
    for path in $(repo_packages) "$REPO_ROOT/scripts"; do
        dir="$path"
        [[ "$dir" == /* ]] || dir="$REPO_ROOT/$dir"
        hits="$(grep -RInE --exclude=verify.sh --exclude=test.sh \
            '/(home|Users)/[A-Za-z0-9._-]+' "$dir" 2>/dev/null || true)"
        if [[ -n "$hits" ]]; then
            fail "Directorio home fijo en ${path}:"
            printf '%s\n' "$hits" >&2
        fi
    done
    info "Sin directorios home fijos en paquetes Stow ni scripts."
}

check_starship() {
    local config="$REPO_ROOT/.config/starship.toml"
    local target="$HOME/.config/starship.toml"

    if [[ ! -f "$config" ]]; then
        fail "Falta .config/starship.toml en el repositorio."
        return
    fi
    if [[ ! -L "$target" ]]; then
        fail "~/.config/starship.toml no es un enlace Stow."
        return
    fi
    if [[ "$(readlink -f -- "$target" || true)" != "$config" ]]; then
        fail "~/.config/starship.toml no apunta al repositorio."
        return
    fi
    info "La configuración de Starship está enlazada al repositorio."

    if ! have starship; then
        skip "starship no está instalado; no se valida con 'starship config'."
        return
    fi
    if VISUAL=cat EDITOR=cat timeout 10 starship config >/dev/null 2>&1; then
        info "Configuración de Starship válida."
    else
        fail "La validación de la configuración de Starship falló."
    fi
}

check_git() {
    local file="$REPO_ROOT/home/.gitconfig"
    if git config -f "$file" --list >/dev/null 2>&1; then
        info "Configuración de Git sintácticamente válida."
    else
        fail "Configuración de Git inválida: ${file#"$REPO_ROOT"/}"
    fi

    if git config -f "$file" --get user.email >/dev/null 2>&1; then
        fail "home/.gitconfig fija user.email; la identidad va en ~/.gitconfig.local."
    else
        info "La identidad de Git no está fijada en el repositorio."
    fi
}

check_apps() {
    local pkg version
    local -a apps=() optional=()
    mapfile -t apps < <(manifest_packages "$REPO_ROOT/packages/apps.txt")

    for pkg in "${apps[@]}"; do
        if pkg_installed "$pkg"; then
            info "aplicación instalada: $pkg (pacman)"
        elif have "$pkg"; then
            info "aplicación disponible en PATH: $pkg"
        else
            fail "Aplicación requerida no instalada: $pkg"
        fi
    done

    mapfile -t optional < <(manifest_packages "$REPO_ROOT/packages/optional.txt")
    for pkg in "${optional[@]}"; do
        if pkg_installed "$pkg"; then
            info "paquete opcional instalado: $pkg (pacman)"
        elif have "$pkg"; then
            info "paquete opcional disponible en PATH: $pkg"
        else
            info "paquete opcional no instalado: $pkg"
        fi
    done

    if have opencode; then
        version="$(opencode --version 2>/dev/null | head -n1 || true)"
        info "OpenCode: ${version:-desconocida}"
    fi
    if have zeditor; then
        version="$(zeditor --version 2>/dev/null | head -n1 || true)"
        info "Zed: ${version:-desconocida}"
    elif have zed; then
        version="$(zed --version 2>/dev/null | head -n1 || true)"
        info "Zed: ${version:-desconocida}"
    fi
}

check_system() {
    local id id_like pretty pacman_version user login_shell

    id="$(os_release_field ID || true)"
    id_like="$(os_release_field ID_LIKE || true)"
    case "$id" in
        arch|cachyos|endeavouros|manjaro|garuda) ;;
        *)
            case " $id_like " in
                *" arch "*) ;;
                *) fail "Sistema no compatible con Arch Linux (ID='${id:-desconocido}')." ;;
            esac
            ;;
    esac

    pretty="$(os_release_field PRETTY_NAME || true)"
    if [[ -n "$pretty" ]]; then
        info "sistema: $pretty"
    else
        fail "No se pudo leer /etc/os-release."
    fi

    if have pacman; then
        pacman_version="$(pacman --version 2>/dev/null | grep -m1 . || true)"
        info "$pacman_version"
    else
        fail "pacman no está disponible."
    fi

    user="$(id -un)"
    login_shell="$(getent passwd "$user" | cut -d: -f7)"
    case "$(basename -- "$login_shell")" in
        bash)
            info "shell de login de $user: Bash ($login_shell)."
            ;;
        zsh)
            info "shell de login de $user: Zsh ($login_shell)."
            ;;
        *)
            fail "shell de login de $user: $login_shell; se espera bash o zsh."
            ;;
    esac

    info "sesión: ${XDG_CURRENT_DESKTOP:-desconocida} / ${XDG_SESSION_TYPE:-desconocido}"

    if have gh; then
        if gh auth status >/dev/null 2>&1; then
            info "GitHub CLI autenticado."
        else
            warn "GitHub CLI instalado pero sin autenticación; ejecutá: gh auth login"
        fi
    else
        skip "GitHub CLI (gh) no está en PATH."
    fi
}

check_secrets() {
    local files hits
    files="$(find "$REPO_ROOT" -path "$REPO_ROOT/.git" -prune -o -type f \
        \( -name service.json -o -name auth.json -o -name .env -o -name id_rsa -o -name '*.pem' \) -print)"
    if [[ -n "$files" ]]; then
        fail "Archivo(s) sensible(s) dentro del repositorio:"
        printf '%s\n' "$files" >&2
    else
        info "Sin service.json/auth.json/.env/claves privadas dentro del repositorio."
    fi

    if git -C "$REPO_ROOT" rev-parse --git-dir >/dev/null 2>&1; then
        hits="$(git -C "$REPO_ROOT" grep --untracked -nEI \
            '(sk-[A-Za-z0-9]{16,}|gh[pousr]_[A-Za-z0-9]{20,}|-----BEGIN [A-Z ]*PRIVATE KEY-----|"password"[[:space:]]*:[[:space:]]*"[^"]+")' \
            -- . 2>/dev/null || true)"
        if [[ -n "$hits" ]]; then
            fail "Posible secreto en archivos versionados:"
            printf '%s\n' "$hits" >&2
        else
            info "Sin secretos evidentes en archivos versionados."
        fi

        local aws_files aws_history
        aws_files="$(git -C "$REPO_ROOT" grep -lEI 'AKIA[0-9A-Z]{16}' -- . 2>/dev/null || true)"
        if [[ -n "$aws_files" ]]; then
            fail "Posible clave de acceso AWS en el árbol de trabajo (valores no impresos):"
            printf '%s\n' "$aws_files" >&2
        fi

        aws_history="$(
            git -C "$REPO_ROOT" rev-list --all 2>/dev/null | while IFS= read -r commit; do
                git -C "$REPO_ROOT" grep -l -E 'AKIA[0-9A-Z]{16}' "$commit" 2>/dev/null || true
            done | sort -u | head -n 20
        )"
        if [[ -n "$aws_history" ]]; then
            warn "Blobs históricos coinciden con el patrón de clave AWS; revisar antes de publicar (valores no impresos):"
            printf '%s\n' "$aws_history" | sed 's/^/    /' >&2
        else
            info "Sin patrón de clave AWS en la historia de Git."
        fi

        local api_pattern api_files weather_files api_history
        api_pattern="OPENWEATHERMAP_API_KEY[[:space:]]*=[[:space:]]*[\"'][0-9A-Fa-f]{32}|appid=[0-9A-Fa-f]{32}"
        api_files="$(git -C "$REPO_ROOT" grep --untracked -lEI "$api_pattern" -- . 2>/dev/null || true)"
        weather_files="$(git -C "$REPO_ROOT" grep --untracked -lEI \
            '[0-9A-Fa-f]{32}' -- '*weather*' 2>/dev/null || true)"
        if [[ -n "$weather_files" ]]; then
            api_files="${api_files:+$api_files$'\n'}$weather_files"
        fi
        if [[ -n "$api_files" ]]; then
            fail "Posible clave de API en el árbol de trabajo (valores no impresos):"
            printf '%s\n' "$api_files" | sort -u >&2
        fi
        api_history="$(
            git -C "$REPO_ROOT" rev-list --all 2>/dev/null | while IFS= read -r commit; do
                git -C "$REPO_ROOT" grep -l -E "$api_pattern" "$commit" 2>/dev/null || true
                git -C "$REPO_ROOT" grep -l -E '[0-9A-Fa-f]{32}' "$commit" -- '*weather*' 2>/dev/null || true
            done | sort -u | head -n 20
        )"
        if [[ -n "$api_history" ]]; then
            warn "Blobs históricos coinciden con patrones de clave de API; revisar antes de publicar (valores no impresos):"
            printf '%s\n' "$api_history" | sed 's/^/    /' >&2
        else
            info "Sin patrón de clave de API en la historia de Git."
        fi
    fi
}

check_opencode() {
    check_jsonc "$REPO_ROOT/.config/opencode/opencode.jsonc"
    check_jsonc "$REPO_ROOT/.config/opencode/dcp.jsonc"
    check_jsonc "$REPO_ROOT/.config/opencode/examples/opencode.omniroute.jsonc"

    if ! have opencode; then
        skip "OpenCode CLI no encontrado; se omite la comprobación de plugins."
        return
    fi

    info "OpenCode CLI: $(opencode --version 2>/dev/null | head -n1)"

    local output
    if ! output="$(opencode plugin list 2>&1)"; then
        warn "No se pudieron listar los plugins de OpenCode (puede requerir red o primer inicio):"
        printf '%s\n' "$output" | sed -n '1,6p' | sed 's/^/    /' >&2
        return
    fi

    printf '%s\n' "$output" | sed 's/^/    /'
    if grep -q 'opencode-dcp' <<<"$output"; then
        info "El plugin DCP es visible para OpenCode."
    else
        warn "opencode-dcp aún no aparece; se descargará en el primer inicio."
    fi
}

check_ghostty() {
    local config="$REPO_ROOT/.config/ghostty/config.ghostty"
    local fallback="$REPO_ROOT/assets/ghostty/dankcolors"

    if [[ ! -f "$config" ]]; then
        fail "Falta .config/ghostty/config.ghostty."
        return
    fi
    if [[ -e "$REPO_ROOT/ghostty" ]]; then
        fail "El repositorio todavía contiene un paquete ghostty/."
    fi
    if [[ ! -f "$fallback" ]]; then
        fail "Falta el tema de respaldo de Ghostty: assets/ghostty/dankcolors."
    elif [[ -e "$REPO_ROOT/.config/ghostty/themes/dankcolors" ]]; then
        fail "El tema local de Ghostty no debe estar dentro del paquete Stow .config."
    else
        info "Tema de respaldo de Ghostty presente y fuera del paquete Stow .config."
    fi
    local hits
    hits="$(grep -RInE '^[[:space:]]*(background|foreground|palette|cursor-color|selection-background|selection-foreground|theme|window-theme)[[:space:]]*=' \
        "$REPO_ROOT/.config/ghostty/personal.conf" 2>/dev/null || true)"
    if [[ -n "$hits" ]]; then
        fail ".config/ghostty/personal.conf contiene claves de tema o color; solo se permiten preferencias."
        printf '%s\n' "$hits" >&2
    else
        info "El fragmento personal de Ghostty no define tema ni colores."
    fi

    if (( REPO_ONLY )); then
        return
    fi

    if ! have ghostty; then
        skip "ghostty no está instalado; no se valida la configuración efectiva."
        return
    fi
    if ghostty +validate-config >/dev/null 2>&1; then
        info "Configuración de Ghostty válida."
    else
        fail "Ghostty rechazó su configuración (ejecutá: ghostty +validate-config)."
    fi

    local effective
    if effective="$(ghostty +show-config --no-pager 2>/dev/null)"; then
        local shell_cmd
        shell_cmd="$(printf '%s\n' "$effective" | sed -n 's/^command = //p' | head -n1 || true)"
        if [[ -n "$shell_cmd" ]]; then
            info "Comando de shell de Ghostty: $shell_cmd"
        fi
    else
        skip "No se pudo leer la configuración efectiva de Ghostty."
    fi
}

check_links() {
    local pkg base file rel target

    for pkg in home .config; do
        if [[ "$pkg" == home ]]; then
            base="$HOME"
        else
            base="$HOME/.config"
        fi
        while IFS= read -r -d '' file; do
            rel="${file#"$REPO_ROOT/$pkg"/}"
            target="$base/$rel"

            if [[ "$pkg" == .config && ( "$rel" == hypr || "$rel" == hypr/* ) ]]; then
                if [[ -L "$target" ]]; then
                    check_link "$target" "$file"
                else
                    info "hypr es opcional y no está desplegado; se omite su comprobación."
                fi
                continue
            fi
            if [[ "$pkg" == .config && "$rel" == git/delta.gitconfig ]]; then
                if have delta || [[ -L "$target" ]]; then
                    check_link "$target" "$file"
                else
                    info "delta no está instalado; se omite git/delta.gitconfig."
                fi
                continue
            fi
            check_link "$target" "$file"
        done < <(find "$REPO_ROOT/$pkg" -type f -print0)
    done

    # Metadatos únicamente: el estado runtime de OpenCode nunca se lee ni se copia.
    if [[ -e "$HOME/.config/opencode/service.json" && -L "$HOME/.config/opencode/service.json" ]]; then
        fail "~/.config/opencode/service.json no debe ser un enlace simbólico."
    fi
}

main() {
    log "Verificando dotfiles ($([[ "$REPO_ONLY" == 1 ]] && echo 'solo repositorio' || echo 'despliegue'))."

    check_syntax
    check_stow_structure
    check_stow_simulation
    check_repo_hygiene
    check_shell_config
    check_zsh_config
    check_portability
    check_git
    check_secrets
    check_opencode
    check_ghostty

    if (( REPO_ONLY )); then
        log "Comprobaciones de repositorio finalizadas."
    else
        check_system
        check_starship
        check_apps
        check_links
        log "Comprobaciones de despliegue finalizadas."
    fi

    if (( failures > 0 )); then
        die "Verificación finalizada con $failures problema(s) y $skips comprobación(es) omitida(s)."
    fi
    log "Todas las comprobaciones ejecutadas pasaron ($skips omitidas)."
}

main "$@"
