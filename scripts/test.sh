#!/usr/bin/env bash
# scripts/test.sh — pruebas offline del repositorio.
#
# Seguro por diseño: nunca despliega en el $HOME real ni accede a la red para
# descargar herramientas. Cada prueba de despliegue usa un HOME temporal bajo
# mktemp. Si falta una herramienta (por ejemplo stow), la prueba se informa
# como NOT TESTED y no se descarga ni compila nada.

# Las comillas simples en patrones grep/script contienen $ literal a propósito.
# shellcheck disable=SC2016

# shellcheck disable=SC1091
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

TMPROOT="$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-test.XXXXXX")"
cleanup() { rm -rf -- "$TMPROOT"; }
trap cleanup EXIT

PASS=0
FAIL=0
SKIP=0

ok()   { PASS=$((PASS + 1)); printf '  [ok]   %s\n' "$*"; }
bad()  { FAIL=$((FAIL + 1)); printf '  [fallo] %s\n' "$*"; }
skipped() { SKIP=$((SKIP + 1)); printf '  [NOT TESTED] %s\n' "$*"; }

assert_file() {
    if [[ -f "$1" ]]; then ok "$2"; else bad "$2"; fi
}

assert_no_path() {
    if [[ ! -e "$1" && ! -L "$1" ]]; then ok "$2"; else bad "$2"; fi
}

assert_link_to() {
    if [[ -L "$1" && "$(readlink -f -- "$1")" == "$2" ]]; then
        ok "$3"
    else
        bad "$3"
    fi
}

section() { printf '\n== %s ==\n' "$*"; }

jsonc_valid() {
    python3 - "$1" <<'PY'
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
}

ensure_stow() {
    if have stow; then
        ok "stow disponible: $(stow --version | head -n1)"
        return 0
    fi
    return 1
}

section "Sintaxis Bash"
while IFS= read -r file; do
    if bash -n "$file"; then
        ok "sintaxis: ${file#"$REPO_ROOT"/}"
    else
        bad "sintaxis: ${file#"$REPO_ROOT"/}"
    fi
done < <(
    printf '%s\n' "$REPO_ROOT/bootstrap.sh" "$REPO_ROOT/install"
    find "$REPO_ROOT/scripts" -maxdepth 1 -name '*.sh' -type f | sort
    printf '%s\n' "$REPO_ROOT/home/.bashrc" "$REPO_ROOT/home/.bash_profile" \
        "$REPO_ROOT/.config/bash/pacman.sh"
)

section "Sintaxis Zsh"
if have zsh; then
    while IFS= read -r -d '' file; do
        if zsh -n "$file"; then
            ok "sintaxis: ${file#"$REPO_ROOT"/}"
        else
            bad "sintaxis: ${file#"$REPO_ROOT"/}"
        fi
    done < <(find "$REPO_ROOT/.config/zsh" -type f -print0)
else
    skipped "zsh no está instalado; no se validó la sintaxis del paquete zsh."
fi

section "ShellCheck"
if have shellcheck; then
    if shellcheck -x "$REPO_ROOT/bootstrap.sh" "$REPO_ROOT/install" "$REPO_ROOT"/scripts/*.sh; then
        ok "ShellCheck pasó."
    else
        bad "ShellCheck informó problemas."
    fi
else
    skipped "shellcheck no está instalado (no se agrega como dependencia)."
fi

section "JSONC"
for file in "$REPO_ROOT"/.config/opencode/*.jsonc "$REPO_ROOT"/.config/opencode/examples/*.jsonc; do
    if jsonc_valid "$file"; then
        ok "JSONC: ${file#"$REPO_ROOT"/}"
    else
        bad "JSONC: ${file#"$REPO_ROOT"/}"
    fi
done

section "Manifiestos de paquetes"
declare -A seen=()
duplicates=0
for manifest in "$REPO_ROOT"/packages/*.txt; do
    while IFS= read -r pkg; do
        [[ -n "$pkg" ]] || continue
        if [[ -n "${seen[$pkg]:-}" ]]; then
            bad "paquete duplicado '$pkg' en ${manifest##*/} y ${seen[$pkg]}"
            duplicates=$((duplicates + 1))
        else
            seen[$pkg]="$manifest"
        fi
        [[ "$pkg" =~ ^[a-z0-9@._+-]+$ ]] || bad "nombre de paquete sospechoso: $pkg"
    done < <(manifest_packages "$manifest")
done
(( duplicates == 0 )) && ok "sin nombres de paquete duplicados entre manifiestos."

if have pacman; then
    missing=0
    for pkg in "${!seen[@]}"; do
        if ! pkg_available "$pkg"; then
            bad "paquete no disponible en los repositorios oficiales: $pkg"
            missing=$((missing + 1))
        fi
    done
    (( missing == 0 )) && ok "todos los paquetes de los manifiestos existen en los repositorios oficiales."
else
    skipped "pacman no está disponible; no se comprobó la disponibilidad de paquetes."
fi

section "Invariantes del repositorio"
if grep -q '^--no-folding$' "$REPO_ROOT/.stowrc"; then
    ok ".stowrc usa --no-folding."
else
    bad ".stowrc no usa --no-folding."
fi

if grep -q '^--target=\$HOME$' "$REPO_ROOT/.stowrc"; then
    ok ".stowrc apunta a \$HOME para el paquete home."
else
    bad ".stowrc no fija --target=\$HOME."
fi

home_hits="$(grep -RInE --exclude=test.sh --exclude=verify.sh \
    '/(home|Users)/[A-Za-z0-9._-]+' \
    "$REPO_ROOT/home" "$REPO_ROOT/.config" "$REPO_ROOT/scripts" 2>/dev/null || true)"
if [[ -z "$home_hits" ]]; then
    ok "sin directorios home fijos en paquetes Stow ni scripts."
else
    bad "se encontró un directorio home fijo en paquetes o scripts."
    printf '%s\n' "$home_hits" >&2
fi

if grep -RInE --exclude=test.sh '^[^#]*stow[[:space:]].*--adopt' \
    "$REPO_ROOT/scripts" "$REPO_ROOT/bootstrap.sh" >/dev/null 2>&1; then
    bad "un script usa stow --adopt."
else
    ok "ningún script usa stow --adopt."
fi

legacy_pattern="om""archy|D""MS|dux""labs|--with-om""archy|is_om""archy"
if grep -RInEi --exclude-dir=.git -- "$legacy_pattern" "$REPO_ROOT" >/dev/null 2>&1; then
    bad "quedan referencias heredadas en el repositorio."
else
    ok "sin referencias heredadas en el repositorio."
fi

assert_no_path "$REPO_ROOT/ghostty" "no existe un paquete ghostty/."
assert_file "$REPO_ROOT/.config/ghostty/config.ghostty" "existe la configuración canónica de Ghostty."
assert_file "$REPO_ROOT/assets/ghostty/dankcolors" "existe el tema de respaldo de Ghostty."
assert_no_path "$REPO_ROOT/.config/ghostty/themes/dankcolors" \
    "el tema de respaldo de Ghostty queda fuera del paquete Stow .config."
assert_file "$REPO_ROOT/.config/starship.toml" "existe la configuración canónica de Starship."
assert_file "$REPO_ROOT/.config/ghostty/personal.conf" "existe el fragmento personal de Ghostty."
assert_file "$REPO_ROOT/.config/hypr/bindings.lua" "existe el archivo personal de bindings de Hyprland."
assert_file "$REPO_ROOT/.agents/skills/documentacion-tecnica-es/SKILL.md" "existe el skill de documentación técnica en español."

if head -n1 "$REPO_ROOT/.agents/skills/documentacion-tecnica-es/SKILL.md" | grep -qx -- '---' &&
    grep -q '^name: documentacion-tecnica-es$' "$REPO_ROOT/.agents/skills/documentacion-tecnica-es/SKILL.md" &&
    grep -q '^description:' "$REPO_ROOT/.agents/skills/documentacion-tecnica-es/SKILL.md"; then
    ok "el skill de documentación tiene frontmatter name/description."
else
    bad "el skill de documentación no tiene el frontmatter esperado."
fi

if grep -qx 'zed' "$REPO_ROOT/packages/optional.txt" &&
    ! grep -qx 'zed' "$REPO_ROOT/packages/apps.txt"; then
    ok "Zed está clasificado como paquete opcional."
else
    bad "Zed debe ser opcional (packages/optional.txt, no packages/apps.txt)."
fi

if grep -qE '^o\.rebind\("SUPER \+ F".*mode = "maximized"' \
        "$REPO_ROOT/.config/hypr/bindings.lua" &&
    grep -qE '^o\.rebind\("SUPER \+ ALT \+ F".*mode = "fullscreen"' \
        "$REPO_ROOT/.config/hypr/bindings.lua"; then
    ok "Super+F es ancho completo y Super+Alt+F es pantalla completa."
else
    bad "los overrides de Hyprland están incompletos o invertidos."
fi

if grep -qE '^[[:space:]]*hl\.bind\("SUPER( \+ ALT)? \+ F"' \
        "$REPO_ROOT/.config/hypr/bindings.lua"; then
    bad "el override de Hyprland usa hl.bind y puede duplicar un binding por defecto."
else
    ok "el override de Hyprland usa rebind, no bind directo."
fi

if grep -Eq '^[[:space:]]*(background|foreground|palette|cursor-color|selection-background|selection-foreground|theme|window-theme)[[:space:]]*=' \
    "$REPO_ROOT/.config/ghostty/personal.conf"; then
    bad "el fragmento personal de Ghostty define claves de tema o color."
else
    ok "el fragmento personal de Ghostty no tiene claves de tema ni color."
fi

help_out="$("$REPO_ROOT/scripts/deploy-dotfiles.sh" --help 2>&1)"
if grep -q -- '--apply' <<<"$help_out" && grep -q -- '--with-hypr' <<<"$help_out"; then
    ok "deploy-dotfiles.sh documenta --apply y --with-hypr."
else
    bad "deploy-dotfiles.sh no documenta --apply y --with-hypr."
fi
if grep -q -- '--apply' <<<"$("$REPO_ROOT/scripts/bootstrap.sh" --help 2>&1)"; then
    ok "bootstrap.sh documenta --apply."
else
    bad "bootstrap.sh no documenta --apply."
fi

assert_file "$REPO_ROOT/install" "existe el instalador integral ./install."
if [[ -x "$REPO_ROOT/install" ]]; then
    ok "install es ejecutable."
else
    bad "install no es ejecutable."
fi
install_help="$("$REPO_ROOT/install" --help 2>&1 || true)"
for opt in --dry-run --with-hypr --help; do
    if grep -q -- "$opt" <<<"$install_help"; then
        ok "install documenta $opt."
    else
        bad "install no documenta $opt."
    fi
done
for pkg in mise uv tmux neovim git-delta rust podman git-filter-repo zsh starship zoxide fzf git ghostty stow; do
    if [[ -n "${seen[$pkg]:-}" ]]; then
        ok "paquete requerido declarado: $pkg"
    else
        bad "paquete requerido sin declarar en packages/*.txt: $pkg"
    fi
done
if grep -RInE --exclude=test.sh --exclude=verify.sh -- '(pacman|helper)[^#]*--noconfirm' \
    "$REPO_ROOT/install" "$REPO_ROOT/scripts" 2>/dev/null |
    grep -vE ':[0-9]+:[[:space:]]*#' >/dev/null 2>&1; then
    bad "algún instalador usa --noconfirm."
else
    ok "ningún instalador usa --noconfirm."
fi

section "Git y secretos"
if git -C "$REPO_ROOT" config -f "$REPO_ROOT/home/.gitconfig" --list >/dev/null 2>&1; then
    ok "home/.gitconfig es válido."
else
    bad "home/.gitconfig es inválido."
fi
if git -C "$REPO_ROOT" config -f "$REPO_ROOT/home/.gitconfig" --get user.email >/dev/null 2>&1; then
    bad "home/.gitconfig fija user.email."
else
    ok "home/.gitconfig no fija identidad."
fi

section "Simulación Stow"
if ensure_stow; then
    sim_home="$TMPROOT/sim-home"
    mkdir -p "$sim_home/.config"
    mapfile -t ignore < <(stow_ignore_args 0)
    if sim_out="$(cd -- "$REPO_ROOT" && stow -n -v -t "$sim_home" home 2>&1 &&
        stow -n -v "${ignore[@]}" -t "$sim_home/.config" .config 2>&1)"; then
        if grep -q '^LINK:' <<<"$sim_out" &&
            ! grep -Eq 'existing target|cannot stow|conflict' <<<"$sim_out" &&
            ! grep -q 'hypr/bindings.lua' <<<"$sim_out" &&
            { have delta || ! grep -q 'git/delta.gitconfig' <<<"$sim_out"; }; then
            if have delta; then
                ok "stow --simulate enlaza home y .config sin hypr e incluye delta en un HOME vacío."
            else
                ok "stow --simulate enlaza home y .config sin hypr ni delta en un HOME vacío."
            fi
        else
            bad "la salida de stow --simulate no fue la esperada."
            printf '%s\n' "$sim_out" >&2
        fi
    else
        bad "stow --simulate falló."
        printf '%s\n' "$sim_out" >&2
    fi
else
    skipped "no se ejecutó la simulación Stow (stow no está instalado)."
fi

section "Despliegue en un HOME temporal"
if have stow; then
    dep_home="$TMPROOT/deploy-home"
    mkdir -p "$dep_home"
    if HOME="$dep_home" DOTFILES_BACKUP_ROOT="$TMPROOT/backups" \
        "$REPO_ROOT/scripts/deploy-dotfiles.sh" --apply --yes >"$TMPROOT/deploy.log" 2>&1; then
        ok "deploy-dotfiles.sh --apply completó en un HOME temporal."
    else
        bad "deploy-dotfiles.sh --apply falló en un HOME temporal."
        sed 's/^/    /' "$TMPROOT/deploy.log" >&2
    fi

    assert_link_to "$dep_home/.bashrc" "$REPO_ROOT/home/.bashrc" "~/.bashrc temporal enlaza al repositorio."
    assert_link_to "$dep_home/.gitconfig" "$REPO_ROOT/home/.gitconfig" "~/.gitconfig temporal enlaza al repositorio."
    assert_link_to "$dep_home/.config/opencode/opencode.jsonc" \
        "$REPO_ROOT/.config/opencode/opencode.jsonc" "la configuración de OpenCode está enlazada."
    assert_link_to "$dep_home/.config/bash/pacman.sh" \
        "$REPO_ROOT/.config/bash/pacman.sh" "pacman.sh está enlazado."
    assert_link_to "$dep_home/.config/ghostty/config.ghostty" \
        "$REPO_ROOT/.config/ghostty/config.ghostty" "la configuración canónica de Ghostty está enlazada."
    assert_link_to "$dep_home/.config/ghostty/personal.conf" \
        "$REPO_ROOT/.config/ghostty/personal.conf" "el fragmento personal de Ghostty está enlazado."
    if [[ -f "$dep_home/.config/ghostty/themes/dankcolors" &&
        ! -L "$dep_home/.config/ghostty/themes/dankcolors" ]] &&
        cmp -s "$REPO_ROOT/assets/ghostty/dankcolors" \
            "$dep_home/.config/ghostty/themes/dankcolors"; then
        ok "el tema de respaldo de Ghostty se copia como archivo regular si falta."
    else
        bad "el tema de respaldo de Ghostty no se instaló correctamente en el HOME temporal."
    fi
    assert_no_path "$dep_home/.config/hypr/bindings.lua" \
        "los bindings opcionales de Hyprland no se despliegan por defecto."
    assert_link_to "$dep_home/.zshrc" "$REPO_ROOT/home/.zshrc" "~/.zshrc temporal enlaza al repositorio."
    assert_link_to "$dep_home/.zshenv" "$REPO_ROOT/home/.zshenv" "~/.zshenv temporal enlaza al repositorio."
    assert_no_path "$dep_home/.config/ghostty/config" "no se despliega un ~/.config/ghostty/config legado."
    assert_link_to "$dep_home/.config/starship.toml" "$REPO_ROOT/.config/starship.toml" \
        "la configuración de Starship está enlazada."
    if ! have delta; then
        assert_no_path "$dep_home/.config/git/delta.gitconfig" \
            "el archivo opcional de delta no se despliega si delta no existe."
    fi

    if HOME="$dep_home" DOTFILES_BACKUP_ROOT="$TMPROOT/backups" \
        "$REPO_ROOT/scripts/deploy-dotfiles.sh" --apply --yes >"$TMPROOT/deploy2.log" 2>&1 &&
        ! grep -q '^LINK:' "$TMPROOT/deploy2.log" &&
        grep -q 'Tema local de Ghostty presente' "$TMPROOT/deploy2.log"; then
        ok "el segundo despliegue es idempotente (no crea enlaces nuevos y preserva el tema)."
    else
        bad "el segundo despliegue no fue idempotente."
        sed 's/^/    /' "$TMPROOT/deploy2.log" >&2
    fi

    if (cd -- "$REPO_ROOT" && stow -D -t "$dep_home" home) >"$TMPROOT/remove-home.log" 2>&1; then
        ok "retirar el paquete home funciona en el HOME temporal."
    else
        bad "falló el retiro del paquete home en el HOME temporal."
        sed 's/^/    /' "$TMPROOT/remove-home.log" >&2
    fi
    assert_no_path "$dep_home/.gitconfig" "retirar home no deja ~/.gitconfig."
    assert_no_path "$dep_home/.bashrc" "retirar home no deja ~/.bashrc."
    assert_link_to "$dep_home/.config/opencode/opencode.jsonc" \
        "$REPO_ROOT/.config/opencode/opencode.jsonc" \
        ".config sigue enlazado tras retirar home."
else
    skipped "no se ejecutó la prueba de despliegue."
fi

section "Simulación por defecto y conflictos"
if have stow; then
    sim_default_home="$TMPROOT/default-sim-home"
    mkdir -p "$sim_default_home"
    printf 'centinela-simulacion\n' >"$sim_default_home/.bashrc"
    if HOME="$sim_default_home" DOTFILES_BACKUP_ROOT="$TMPROOT/backups-default-sim" \
        "$REPO_ROOT/scripts/deploy-dotfiles.sh" >"$TMPROOT/default-sim.log" 2>&1; then
        ok "el despliegue sin --apply finaliza como simulación."
    else
        bad "la simulación por defecto falló."
        sed 's/^/    /' "$TMPROOT/default-sim.log" >&2
    fi
    if [[ "$(cat -- "$sim_default_home/.bashrc")" == "centinela-simulacion" && ! -L "$sim_default_home/.bashrc" ]]; then
        ok "la simulación por defecto no toca el archivo existente."
    else
        bad "la simulación por defecto modificó el archivo existente."
    fi
    assert_no_path "$TMPROOT/backups-default-sim" "la simulación por defecto no crea backups."

    conf_home="$TMPROOT/conflict-home"
    mkdir -p "$conf_home"
    printf 'centinela-conflicto\n' >"$conf_home/.bashrc"
    if HOME="$conf_home" DOTFILES_BACKUP_ROOT="$TMPROOT/backups-conflict" \
        "$REPO_ROOT/scripts/deploy-dotfiles.sh" --apply --yes >"$TMPROOT/conflict.log" 2>&1; then
        ok "el despliegue con conflicto completó."
    else
        bad "el despliegue con conflicto falló."
        sed 's/^/    /' "$TMPROOT/conflict.log" >&2
    fi
    assert_link_to "$conf_home/.bashrc" "$REPO_ROOT/home/.bashrc" "el ~/.bashrc en conflicto fue reemplazado por un enlace."
    backup_file="$(find "$TMPROOT/backups-conflict" -type f -name .bashrc | head -n1)"
    backup_dir="$(find "$TMPROOT/backups-conflict" -mindepth 1 -maxdepth 1 -type d | head -n1)"
    if [[ -n "$backup_file" && "$(cat -- "$backup_file")" == "centinela-conflicto" ]]; then
        ok "el archivo en conflicto se respaldó intacto."
    else
        bad "el archivo en conflicto no se respaldó correctamente."
    fi
    if [[ -n "$backup_dir" && "$(stat -c %a -- "$backup_dir")" == "700" &&
        -f "$backup_dir/manifest.sha256" ]]; then
        ok "el backup de conflicto tiene permisos 700 y manifiesto SHA-256."
    else
        bad "el backup de conflicto no tiene permisos 700 o manifiesto SHA-256."
    fi

    theme_home="$TMPROOT/theme-home"
    mkdir -p "$theme_home/.config/ghostty/themes"
    printf 'background = #000000\n' >"$theme_home/.config/ghostty/themes/dankcolors"
    if HOME="$theme_home" DOTFILES_BACKUP_ROOT="$TMPROOT/backups-theme" \
        "$REPO_ROOT/scripts/deploy-dotfiles.sh" --apply --yes >"$TMPROOT/theme.log" 2>&1; then
        if [[ -f "$theme_home/.config/ghostty/themes/dankcolors" &&
            ! -L "$theme_home/.config/ghostty/themes/dankcolors" ]] &&
            grep -qx 'background = #000000' "$theme_home/.config/ghostty/themes/dankcolors"; then
            ok "el despliegue preserva un tema local de Ghostty existente."
        else
            bad "el despliegue sobrescribió o enlazó el tema local de Ghostty."
        fi
    else
        bad "el despliegue con tema local existente falló."
        sed 's/^/    /' "$TMPROOT/theme.log" >&2
    fi
else
    skipped "no se ejecutaron las pruebas de simulación y conflictos."
fi

section "Fuerza de --dry-run"
if have stow; then
    dry_home="$TMPROOT/dry-home"
    mkdir -p "$dry_home"
    printf 'centinela-dry\n' >"$dry_home/.bashrc"
    if HOME="$dry_home" DOTFILES_BACKUP_ROOT="$TMPROOT/backups-dry" \
        "$REPO_ROOT/scripts/deploy-dotfiles.sh" --dry-run >"$TMPROOT/dry.log" 2>&1; then
        ok "--dry-run finalizó con código 0."
    else
        bad "--dry-run falló."
    fi
    if [[ "$(cat -- "$dry_home/.bashrc")" == "centinela-dry" && ! -L "$dry_home/.bashrc" ]]; then
        ok "--dry-run no tocó el archivo existente."
    else
        bad "--dry-run modificó el archivo existente."
    fi
    assert_no_path "$TMPROOT/backups-dry" "--dry-run no creó backup."
    assert_no_path "$dry_home/.config/ghostty/themes/dankcolors" \
        "--dry-run no creó el tema de respaldo de Ghostty."
else
    skipped "no se ejecutó la prueba de --dry-run."
fi

section "Arch/CachyOS y --with-hypr"
if have stow; then
    cachy_os="$TMPROOT/os-release-cachyos"
    cat >"$cachy_os" <<'EOF'
NAME="CachyOS Linux"
ID=cachyos
ID_LIKE=arch
PRETTY_NAME="CachyOS Linux"
EOF
    cachy_home="$TMPROOT/cachy-home"
    mkdir -p "$cachy_home"
    if DOTFILES_OS_RELEASE="$cachy_os" HOME="$cachy_home" \
        DOTFILES_BACKUP_ROOT="$TMPROOT/backups-cachy" \
        "$REPO_ROOT/scripts/deploy-dotfiles.sh" --apply --yes >"$TMPROOT/cachy-deploy.log" 2>&1; then
        ok "el despliegue acepta ID=cachyos (ID_LIKE=arch)."
    else
        bad "el despliegue falló con ID=cachyos."
        sed 's/^/    /' "$TMPROOT/cachy-deploy.log" >&2
    fi
    assert_link_to "$cachy_home/.bashrc" "$REPO_ROOT/home/.bashrc" \
        "el despliegue en CachyOS enlaza los archivos Bash."
    assert_link_to "$cachy_home/.zshrc" "$REPO_ROOT/home/.zshrc" \
        "el despliegue en CachyOS enlaza los archivos Zsh."
    assert_no_path "$cachy_home/.config/hypr/bindings.lua" \
        "el despliegue en CachyOS omite hypr por defecto."

    hypr_home="$TMPROOT/hypr-home"
    mkdir -p "$hypr_home"
    if DOTFILES_OS_RELEASE="$cachy_os" HOME="$hypr_home" \
        DOTFILES_BACKUP_ROOT="$TMPROOT/backups-hypr" \
        "$REPO_ROOT/scripts/deploy-dotfiles.sh" --apply --yes --with-hypr \
        >"$TMPROOT/hypr.log" 2>&1; then
        ok "--with-hypr se acepta en Arch/CachyOS."
    else
        bad "--with-hypr falló en Arch/CachyOS."
        sed 's/^/    /' "$TMPROOT/hypr.log" >&2
    fi
    assert_link_to "$hypr_home/.config/hypr/bindings.lua" \
        "$REPO_ROOT/.config/hypr/bindings.lua" \
        "--with-hypr enlaza el archivo opcional de Hyprland."

    if DOTFILES_OS_RELEASE="$cachy_os" "$REPO_ROOT/scripts/verify.sh" --repo \
        >"$TMPROOT/cachy-verify.log" 2>&1; then
        ok "verify.sh --repo pasa con ID=cachyos."
    else
        bad "verify.sh --repo falló con ID=cachyos."
        sed 's/^/    /' "$TMPROOT/cachy-verify.log" >&2
    fi
else
    skipped "no se ejecutaron las pruebas de Arch/CachyOS (falta stow)."
fi

section "Runtime Zsh en un HOME temporal"
if have zsh && have stow; then
    zsh_home="$TMPROOT/zsh-runtime-home"
    mkdir -p "$zsh_home"
    if HOME="$zsh_home" DOTFILES_BACKUP_ROOT="$TMPROOT/backups-zsh" \
        "$REPO_ROOT/scripts/deploy-dotfiles.sh" --apply --yes >"$TMPROOT/zsh-stow.log" 2>&1; then
        ok "los archivos Zsh se despliegan en un HOME temporal."
    else
        bad "los archivos Zsh no se desplegaron en un HOME temporal."
        sed 's/^/    /' "$TMPROOT/zsh-stow.log" >&2
    fi

    assert_link_to "$zsh_home/.zshrc" "$REPO_ROOT/home/.zshrc" "el despliegue enlazó ~/.zshrc."
    assert_link_to "$zsh_home/.zshenv" "$REPO_ROOT/home/.zshenv" "el despliegue enlazó ~/.zshenv."

    zsh_run() {
        local mode="$1" code="$2" errfile="$3"
        env -i HOME="$zsh_home" TERM=xterm PATH="$zsh_path" zsh "$mode" "$code" 2>"$errfile"
    }
    zsh_path="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

    if zsh_run -c 'exit' "$TMPROOT/zsh-c.err" && [[ ! -s "$TMPROOT/zsh-c.err" ]]; then
        ok "zsh -c inicia limpio (no interactivo)."
    else
        bad "zsh -c imprimió errores."
        sed 's/^/    /' "$TMPROOT/zsh-c.err" >&2
    fi

    if zsh_out="$(zsh_run -ic \
        'print "compinit=$ZSH_COMPINIT_LOADED"; print -l $path' "$TMPROOT/zsh-ic.err")" &&
        [[ ! -s "$TMPROOT/zsh-ic.err" ]]; then
        ok "zsh -ic inicia limpio (interactivo)."
    else
        bad "zsh -ic imprimió errores."
        sed 's/^/    /' "$TMPROOT/zsh-ic.err" >&2
    fi

    if grep -qx 'compinit=1' <<<"$zsh_out"; then
        ok "compinit se ejecuta exactamente una vez por shell interactiva."
    else
        bad "el centinela de compinit no fue 1."
    fi

    if [[ -z "$(printf '%s\n' "$zsh_out" | grep -v '^compinit=' | sort | uniq -d)" ]]; then
        ok "PATH no tiene entradas duplicadas en Zsh."
    else
        bad "PATH tiene entradas duplicadas en Zsh."
    fi

    if zsh_run -lic 'exit' "$TMPROOT/zsh-lic.err" && [[ ! -s "$TMPROOT/zsh-lic.err" ]]; then
        ok "zsh -lic inicia limpio (login)."
    else
        bad "zsh -lic imprimió errores."
        sed 's/^/    /' "$TMPROOT/zsh-lic.err" >&2
    fi

    if zsh_run -ic 'whence -w v mkvenv extract mkpaths gpush uvi uvu uvf uvs uvti uvr uvl uvux' \
        "$TMPROOT/zsh-fn.err" | grep -q 'v: function'; then
        ok "autoload expone las funciones migradas."
    else
        bad "las funciones migradas no están en autoload."
    fi

    if zsh_run -ic 'alias gs g reload' "$TMPROOT/zsh-alias.err" | grep -q 'gs='; then
        ok "los aliases se cargan."
    else
        bad "los aliases no se cargan."
    fi

    if env -i HOME="$zsh_home" TERM=xterm PATH="$zsh_path" ZSH_NO_INTEGRATIONS=1 \
        zsh -ic 'exit' 2>"$TMPROOT/zsh-nointegr.err" && [[ ! -s "$TMPROOT/zsh-nointegr.err" ]]; then
        ok "Zsh inicia limpio con integraciones opcionales desactivadas."
    else
        bad "Zsh falló con integraciones opcionales desactivadas."
        sed 's/^/    /' "$TMPROOT/zsh-nointegr.err" >&2
    fi

    mapfile -t ignore_unstow < <(stow_ignore_args 0)
    if (cd -- "$REPO_ROOT" && HOME="$zsh_home" stow -D -t "$zsh_home" home &&
        HOME="$zsh_home" stow -D "${ignore_unstow[@]}" -t "$zsh_home/.config" .config) \
        >"$TMPROOT/zsh-unstow.log" 2>&1; then
        ok "home y .config se retiran limpios del HOME temporal."
    else
        bad "home/.config no se retiraron del HOME temporal."
    fi
    assert_no_path "$zsh_home/.zshrc" "sin enlace residual ~/.zshrc."
    assert_no_path "$zsh_home/.zshenv" "sin enlace residual ~/.zshenv."
    assert_no_path "$zsh_home/.zprofile" "sin enlace residual ~/.zprofile."
else
    skipped "no se ejecutaron las pruebas de runtime Zsh (falta zsh o stow)."
fi

section "Reubicación y .stowrc"
if have stow; then
    alt_repo="$TMPROOT/otra-ruta/dotfiles"
    mkdir -p "$alt_repo"
    tar -C "$REPO_ROOT" --exclude=.git --exclude='*.local' -cf - . | tar -C "$alt_repo" -xf -
    alt_home="$TMPROOT/alt-home"
    mkdir -p "$alt_home"

    if HOME="$alt_home" DOTFILES_BACKUP_ROOT="$TMPROOT/backups-alt" \
        "$alt_repo/scripts/deploy-dotfiles.sh" --apply --yes >"$TMPROOT/alt-deploy.log" 2>&1; then
        ok "deploy-dotfiles.sh funciona desde un repositorio fuera de ~/dotfiles."
    else
        bad "deploy-dotfiles.sh falló desde un repositorio reubicado."
        sed 's/^/    /' "$TMPROOT/alt-deploy.log" >&2
    fi
    assert_link_to "$alt_home/.bashrc" "$alt_repo/home/.bashrc" \
        "el despliegue reubicado enlaza al repositorio reubicado."

    rc_home="$TMPROOT/stowrc-home"
    mkdir -p "$rc_home"
    if rc_out="$(cd -- "$alt_repo" && HOME="$rc_home" stow -n -v home 2>&1)" &&
        grep -q '^LINK: \.gitconfig' <<<"$rc_out"; then
        ok ".stowrc apunta a HOME al ejecutar Stow manualmente desde otra ubicación."
    else
        bad ".stowrc --target=\$HOME no funcionó desde un repositorio reubicado."
        printf '%s\n' "$rc_out" >&2
    fi
else
    skipped "no se ejecutó la prueba de reubicación (falta stow)."
fi

section "Preferencias personales de Ghostty"
ghost_home="$TMPROOT/ghostty-home"
mkdir -p "$ghost_home/.config/ghostty"
printf '# archivo base local\nfont-size = 12\n' >"$ghost_home/.config/ghostty/config"
if HOME="$ghost_home" DOTFILES_BACKUP_ROOT="$TMPROOT/backups-ghostty" \
    "$REPO_ROOT/scripts/ghostty-personal.sh" --yes >"$TMPROOT/ghostty.log" 2>&1; then
    ok "ghostty-personal.sh aplicó preferencias en un HOME temporal."
else
    bad "ghostty-personal.sh falló."
    sed 's/^/    /' "$TMPROOT/ghostty.log" >&2
fi

if grep -q 'dotfiles: preferencias personales' "$ghost_home/.config/ghostty/config"; then
    ok "se agregó el bloque personal."
else
    bad "no se agregó el bloque personal."
fi
if grep -qx 'font-size = 12' "$ghost_home/.config/ghostty/config"; then
    ok "se preservó el contenido base del archivo local."
else
    bad "cambió el contenido base del archivo local."
fi

hash1="$(sha256sum "$ghost_home/.config/ghostty/config" | awk '{print $1}')"
HOME="$ghost_home" DOTFILES_BACKUP_ROOT="$TMPROOT/backups-ghostty" \
    "$REPO_ROOT/scripts/ghostty-personal.sh" --yes >"$TMPROOT/ghostty2.log" 2>&1 || true
hash2="$(sha256sum "$ghost_home/.config/ghostty/config" | awk '{print $1}')"
if [[ "$hash1" == "$hash2" ]]; then
    ok "ghostty-personal.sh es idempotente."
else
    bad "ghostty-personal.sh modificó el archivo en la segunda ejecución."
fi

if HOME="$ghost_home" DOTFILES_BACKUP_ROOT="$TMPROOT/backups-ghostty" \
    "$REPO_ROOT/scripts/ghostty-personal.sh" --yes --remove >"$TMPROOT/ghostty3.log" 2>&1; then
    if ! grep -q 'dotfiles: preferencias personales' "$ghost_home/.config/ghostty/config"; then
        ok "--remove limpió el bloque personal."
    else
        bad "--remove dejó el bloque personal."
    fi
else
    bad "--remove falló."
fi

section "Instalador integral"
if have stow && have pacman; then
    inst_home="$TMPROOT/install-home"
    mkdir -p "$inst_home"
    if HOME="$inst_home" DOTFILES_BACKUP_ROOT="$TMPROOT/install-backups" \
        "$REPO_ROOT/install" --dry-run >"$TMPROOT/install-dry.log" 2>&1; then
        ok "install --dry-run finaliza sin cambios."
    else
        bad "install --dry-run falló."
        sed 's/^/    /' "$TMPROOT/install-dry.log" >&2
    fi
    assert_no_path "$inst_home/.config" "install --dry-run no crea directorios en HOME."
    if HOME="$inst_home" DOTFILES_BACKUP_ROOT="$TMPROOT/install-backups" \
        "$REPO_ROOT/install" --dry-run --with-hypr >"$TMPROOT/install-hypr.log" 2>&1 &&
        grep -q 'hypr:.*incluido' "$TMPROOT/install-hypr.log"; then
        ok "install --dry-run --with-hypr incluye Hyprland."
    else
        bad "install --dry-run --with-hypr falló."
    fi
else
    skipped "no se ejecutó install --dry-run (faltan pacman o stow)."
fi

section "Verificación de solo repositorio"
if "$REPO_ROOT/scripts/verify.sh" --repo >"$TMPROOT/verify.log" 2>&1; then
    ok "verify.sh --repo pasó."
else
    bad "verify.sh --repo falló."
    sed 's/^/    /' "$TMPROOT/verify.log" >&2
fi

printf '\n== Resumen ==\n'
printf 'pasaron: %d, fallaron: %d, NOT TESTED: %d\n' "$PASS" "$FAIL" "$SKIP"
if (( FAIL > 0 )); then
    exit 1
fi
