#!/usr/bin/env bash
# scripts/diagnose-system.sh — diagnóstico de solo lectura para Arch Linux.
#
# Informa sistema, escritorio, actualizaciones, kernel/reinicio, firmware,
# Secure Boot, NVIDIA, Flatpak, FUSE/AppImage, contenedores, SSH/GitHub,
# NetBird/CIFS, Bluetooth, shell de login y aplicaciones administradas.
# Nunca instala, habilita ni edita nada.

# El patrón a && ok || warn es intencional en este informe de solo lectura.
# shellcheck disable=SC2015

# shellcheck disable=SC1091
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

usage() {
    cat <<'EOF'
Uso: scripts/diagnose-system.sh [opciones]

Opciones:
  -h, --help  Mostrar esta ayuda.

El script solo lee el sistema. Puede consultar metadatos de paquetes por red,
pero no cambia paquetes, servicios ni configuración.
EOF
}

while (($#)); do
    case "$1" in
        -h|--help) usage; exit 0 ;;
        *) die "Opción desconocida: $1" ;;
    esac
    shift
done

ok()    { printf '  [ok]   %s\n' "$*"; }
warnc() { printf '  [aviso] %s\n' "$*"; }
note()  { printf '  [info] %s\n' "$*"; }
section() { printf '\n== %s ==\n' "$*"; }

main() {
    require_arch

    section "Sistema"
    note "$(os_release_field PRETTY_NAME || echo 'desconocido')"
    note "kernel: $(uname -r) ($(uname -m))"
    note "$(pacman --version | grep -m1 . || true)"
    note "paquetes instalados: $(pacman -Qq | wc -l)"

    section "Escritorio y sesión"
    note "sesión: ${XDG_CURRENT_DESKTOP:-desconocida} / ${XDG_SESSION_TYPE:-desconocido}"
    if have hyprctl; then
        note "Hyprland: $(hyprctl version 2>/dev/null | head -n1 || true)"
    fi
    if have niri; then
        note "Niri: $(niri --version 2>/dev/null | head -n1 || true)"
    fi
    note "El escritorio y sus archivos generados están fuera de este repositorio."

    section "Actualizaciones y reinicio"
    local updates
    if have checkupdates; then
        updates="$( { checkupdates 2>/dev/null || true; } | wc -l )"
    else
        updates="$( { pacman -Qu 2>/dev/null || true; } | wc -l )"
    fi
    if (( updates > 0 )); then
        warnc "$updates actualización(es) de paquetes disponibles (ejecutá: sudo pacman -Syu)"
    else
        ok "No se informan actualizaciones de paquetes."
    fi

    local running newest
    running="$(uname -r)"
    newest="$(find /usr/lib/modules -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>/dev/null | sort -V | tail -n1)"
    if [[ -n "$newest" && "$running" != "$newest" ]]; then
        warnc "El kernel activo $running difiere del último instalado $newest."
    else
        ok "No se detecta un reinicio pendiente por kernel."
    fi

    section "Firmware (fwupd)"
    if pkg_installed fwupd; then
        ok "fwupd: $(fwupdmgr --version 2>/dev/null | awk '/org.freedesktop.fwupd/{print $NF; exit}')"
        systemctl is-active fwupd >/dev/null 2>&1 && ok "Servicio fwupd activo." || note "Servicio fwupd inactivo."
        note "Revisar actualizaciones manualmente: sudo fwupdmgr refresh --force && sudo fwupdmgr get-updates"
    else
        note "fwupd no está instalado (opcional)."
    fi

    section "Secure Boot y NVIDIA"
    if have mokutil; then
        note "$(mokutil --sb-state 2>&1 | head -n1)"
    else
        note "mokutil no está instalado (opcional); no se puede leer el estado de Secure Boot."
    fi

    local nvidia_gpu="" nvidia_smi="" nvidia_pkgs="" nvidia_module=0 nvidia_lspci=0
    if have lspci; then
        nvidia_gpu="$(lspci 2>/dev/null | grep -iE 'vga|3d|display' | grep -i nvidia | head -n1 || true)"
        if lspci -k 2>/dev/null | grep -A3 -iE 'vga|3d|display' | grep -qi 'Kernel driver in use: nvidia'; then
            nvidia_lspci=1
        fi
    fi
    if have nvidia-smi; then
        nvidia_smi="$(timeout 5 nvidia-smi --query-gpu=name,driver_version --format=csv,noheader 2>/dev/null | head -n1 || true)"
    fi
    if [[ -d /sys/module/nvidia ]]; then
        nvidia_module=1
    fi
    nvidia_pkgs="$(pacman -Qq 2>/dev/null | grep -E '(^|-)nvidia(-|$)' | tr '\n' ' ' || true)"

    if [[ -n "$nvidia_gpu" || -n "$nvidia_smi" ]]; then
        if [[ -n "$nvidia_gpu" ]]; then
            note "GPU NVIDIA: $(cut -d: -f3 <<<"$nvidia_gpu" | sed 's/^ //')"
        else
            note "GPU NVIDIA: ${nvidia_smi%%,*}"
        fi

        if [[ -n "$nvidia_smi" ]]; then
            ok "Driver NVIDIA activo: $nvidia_smi"
        elif (( nvidia_module )); then
            ok "Módulo de kernel nvidia activo (/sys/module/nvidia)."
        elif (( nvidia_lspci )); then
            warnc "lspci informa 'Kernel driver in use: nvidia', pero nvidia-smi no respondió."
        else
            warnc "Hay GPU NVIDIA pero no se detecta un driver NVIDIA activo."
        fi

        if [[ -n "$nvidia_pkgs" ]]; then
            note "Paquetes NVIDIA instalados: $nvidia_pkgs"
        else
            note "No se detectaron paquetes NVIDIA en pacman."
        fi
    else
        if ! have lspci; then
            note "lspci no está disponible (pciutils opcional); no se puede detectar GPU NVIDIA."
        else
            note "No se detectó GPU NVIDIA."
        fi
    fi

    section "Flatpak y AppImage"
    if have flatpak; then
        ok "Flatpak: $(flatpak --version 2>/dev/null)"
        note "$(flatpak list --app --columns=application 2>/dev/null | wc -l) aplicación(es) Flatpak instaladas."
    else
        note "Flatpak no está instalado (opcional)."
    fi
    [[ -e /dev/fuse ]] && ok "/dev/fuse presente." || warnc "Falta /dev/fuse; las AppImage no se iniciarán."
    for p in fuse2 fuse3; do
        pkg_installed "$p" && ok "$p instalado." || note "$p no instalado."
    done
    local appimages
    appimages="$( { find "$HOME/Applications" -maxdepth 1 -name '*.AppImage' -type f 2>/dev/null || true; } | wc -l )"
    note "$appimages AppImage(s) en ~/Applications."

    section "Contenedores"
    if pkg_installed podman; then
        ok "Podman: $(podman --version 2>/dev/null)"
    else
        note "Podman no está instalado."
    fi
    if pkg_installed docker; then
        note "Docker: $(docker --version 2>/dev/null)"
        systemctl is-active docker >/dev/null 2>&1 && ok "Servicio docker activo." || note "Servicio docker inactivo."
    else
        note "Docker no está instalado (opcional)."
    fi

    section "SSH y GitHub"
    if systemctl is-active sshd >/dev/null 2>&1; then
        warnc "sshd está activo; confirmá que el acceso remoto sea intencional."
    else
        ok "sshd está inactivo."
    fi
    [[ -f /etc/ssh/ssh_host_ed25519_key ]] && note "Existen claves de host SSH." || note "No hay claves de host SSH (normal si sshd nunca se ejecutó)."
    if have gh; then
        gh auth status 2>&1 | sed 's/^/    /' || true
    else
        note "GitHub CLI (gh) no está instalado."
    fi

    section "NetBird, CIFS y SMB"
    if have netbird; then
        ok "NetBird: $(netbird version 2>/dev/null | head -n1)"
        netbird status >/dev/null 2>&1 && note "Daemon de NetBird accesible." || note "NetBird instalado pero sin conexión."
    else
        note "NetBird no está instalado (opcional)."
    fi
    have mount.cifs && ok "mount.cifs disponible." || note "mount.cifs no disponible (cifs-utils opcional)."
    have smbclient && ok "smbclient disponible." || note "smbclient no disponible (opcional)."

    section "Bluetooth"
    if pkg_installed bluez; then
        systemctl is-active bluetooth >/dev/null 2>&1 && ok "Servicio bluetooth activo." || warnc "Servicio bluetooth inactivo."
        if have rfkill; then
            note "rfkill: $(rfkill list bluetooth 2>/dev/null | tr '\n' ' ' || echo 'sin adaptador')"
        fi
        if have bluetoothctl; then
            note "Controladores: $(bluetoothctl list 2>/dev/null | tr '\n' ' ' || echo 'ninguno')"
        fi
    else
        note "bluez no está instalado (opcional)."
    fi

    section "Shell"
    local user login_shell ghostty_cmd ghostty_name shell_base
    user="$(id -un)"
    login_shell="$(getent passwd "$user" | cut -d: -f7)"
    note "SHELL en entorno (puede estar desactualizado): ${SHELL:-sin definir}"
    note "shell de login de $user: ${login_shell:-desconocido}"
    shell_base="$(basename -- "$login_shell")"
    case "$shell_base" in
        bash)
            ok "Bash es el shell de login: $(bash --version | head -n1)"
            ;;
        zsh)
            ok "Zsh es el shell de login: $(zsh --version 2>/dev/null | head -n1)"
            ;;
        *)
            warnc "El shell de login es $login_shell; se espera bash o zsh."
            ;;
    esac
    if shopt -oq posix; then
        note "Modo POSIX en este shell de diagnóstico: activado."
    else
        note "Modo POSIX en este shell de diagnóstico: desactivado."
    fi
    if [[ -n "${SHELL:-}" && "$(basename -- "$SHELL")" != "$shell_base" ]]; then
        warnc "SHELL=$SHELL no coincide con el shell de login; cerrá sesión y volvé a entrar para actualizar el entorno."
    fi
    if have ghostty; then
        ghostty_cmd="$(ghostty +show-config --no-pager 2>/dev/null | sed -n 's/^command = //p' | head -n1 || true)"
        if [[ -n "$ghostty_cmd" ]]; then
            note "Comando efectivo de Ghostty: $ghostty_cmd"
            ghostty_name="${ghostty_cmd%% *}"
            ghostty_name="${ghostty_name#direct:}"
            if [[ "$(basename -- "$ghostty_name")" != "bash" && "$(basename -- "$ghostty_name")" != "zsh" ]]; then
                warnc "Ghostty está configurado para lanzar '$ghostty_cmd', que no es bash ni zsh."
            fi
        fi
    fi

    section "Aplicaciones administradas"
    for p in ghostty opencode obsidian; do
        pkg_installed "$p" && ok "$p instalado." || warnc "$p no está instalado."
    done
    if pkg_installed zed; then
        ok "zed instalado (opcional)."
    else
        note "zed no está instalado (opcional: ./scripts/install-packages.sh --with-optional)."
    fi
    if have opencode; then
        note "OpenCode: $(opencode --version 2>/dev/null | head -n1 || true)"
    fi

    printf '\nDiagnóstico finalizado (solo lectura).\n'
}

main "$@"
