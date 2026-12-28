# Reproducibilidad en Arch Linux y CachyOS

Este documento separa lo común de lo específico de Omarchy y explica cómo
desplegar el repositorio en una instalación limpia de Arch Linux o CachyOS sin
depender de Omarchy, del nombre de usuario ni de la ubicación del clon.

Fecha de la auditoría y de las pruebas: 2026-12-28.

## Estado validado

- **Probado en esta máquina:** Omarchy 4.6.1 (`ID=omarchy`, `ID_LIKE=arch`,
  kernel `7.3.10-1-omarchy`), GNU Stow 2.4.1, con `HOME` temporales.
- **ShellCheck:** ejecutado dentro de los contenedores sobre
  `bootstrap.sh` y `scripts/*.sh` (`shellcheck -x`): 0 hallazgos.
- **Arch Linux oficial (contenedor Podman descartable):**
  `docker.io/library/archlinux:latest` (`ID=arch`). Se ejecutaron
  `scripts/test.sh` (111 pasaron, 0 fallaron, 2 omitidas) y
  `scripts/verify.sh --repo` (PASS) con ShellCheck instalado dentro del
  contenedor; `install-packages.sh --dry-run --with-optional` mostró el plan de
  paquetes oficiales sin instalar nada en el anfitrión.
- **CachyOS (contenedor Podman descartable):**
  `docker.io/cachyos/cachyos:latest` (`ID=cachyos`, `ID_LIKE=arch`), con los
  mismos resultados de `test.sh` y `verify.sh --repo`.
- **Límites:** los contenedores comparten el kernel del anfitrión y no prueban
  una instalación completa en VM ni el arranque/escritorio; no se ejecutó un
  `bootstrap.sh` real que instalara paquetes en Arch/CachyOS. Las pruebas
  aisladas de Stow, conflictos, retirada, reubicación y `.stowrc` no dependen
  de Omarchy; en Arch/CachyOS el único paquete que se omite automáticamente es
  `hypr`.

## Clasificación de paquetes

| Paquete | Tipo | Destino bajo `$HOME` | Dependencias | Se despliega |
|---|---|---|---|---|
| `bash` | Base común | `.bashrc`, `.bash_profile` | bash | Siempre; la integración con Omarchy se salta si faltan sus archivos |
| `bash-arch` | Base Arch/CachyOS/Omarchy | `.config/bash/pacman.sh` | pacman; `fzf` opcional para `pkgs`/`pkgrm` | Siempre |
| `git` | Base común | `.gitconfig`, `.gitignore_global` | git; `gh` opcional para credenciales HTTPS de GitHub | Siempre |
| `git-delta` | Opcional | `.config/git/delta.gitconfig` | `delta` (`git-delta`) | Solo si `command -v delta` |
| `opencode` | Base común / app opcional | `.config/opencode/*.jsonc`, `AGENTS.md` | opencode | Siempre; si no hay opencode queda inactivo |
| `zsh` | Base común (shell alternativo) | `.zshenv`, `.zprofile`, `.zshrc`, `.config/zsh/**` | zsh; starship/zoxide/fzf/mise/bat opcionales | Siempre; nunca cambia la shell de login |
| `hypr` | **Específico de Omarchy** | `.config/hypr/bindings.lua` | Omarchy + Hyprland con config Lua (`o.rebind`) | Solo con `ID=omarchy` o `--with-omarchy` |
| `ai-rag/` | No es paquete Stow | — | independiente | Nunca lo toca Stow |
| `assets/ghostty/` | Fragmento opcional | — | Ghostty de Omarchy | Solo con `scripts/ghostty-personal.sh` |

Paquetes que **no** existen a propósito: `ghostty`, `starship` y el escritorio.
Sus archivos los administra Omarchy o la instalación local, y el repo no los
duplica. En Arch/CachyOS sin Omarchy esas configuraciones simplemente no se
gestionan.

### Específico de CachyOS

El repositorio no necesita ningún paquete Stow exclusivo de CachyOS ni modifica
kernel, repositorios, systemd, drivers o rendimiento. CachyOS usa pacman y
repositorios compatibles con Arch; `scripts/lib.sh` acepta `ID=cachyos` y
cualquier distribución con `ID_LIKE=arch`.

Lo único a tener en cuenta:

- `packages/base.txt`, `common.txt`, `apps.txt` y `optional.txt` contienen
  paquetes de repositorios oficiales de Arch (disponibles también desde CachyOS).
- No se asume `yay`, `paru` ni ningún helper AUR. El único módulo AUR es
  `scripts/install-netbird.sh`, que es opcional, detecta el helper y falla con
  un mensaje claro si no existe.
- `hypr` no se despliega en CachyOS por defecto porque usa la API Lua de Omarchy.

## Dependencias

Los manifiestos son la única fuente de paquetes:

- `packages/base.txt`: `stow`, `curl`, `jq`, `7zip`, `unzip`, `zsh`.
- `packages/common.txt`: CLI usada por las configuraciones (`ripgrep`, `fzf`,
  `fd`, `bat`, `eza`, `zoxide`, `starship`, `tmux`, `neovim`, `tree`, `python`,
  `git-delta`, `github-cli`, `uv`, `bash-completion`).
- `packages/apps.txt`: `ghostty`, `opencode`, `obsidian`. Se omiten con
  `--no-apps` si no se quieren.
- `packages/optional.txt`: `zed`, `go`, `rust`, `podman`, `obs-studio`
  (`--with-optional`). Zed es opcional y no lo requiere ninguna configuración.

El instalador solo agrega paquetes ausentes con `pacman -S --needed`. Si una
versión de Omarchy provee una herramienta por mise, la omite automáticamente.
No instala nada del AUR, no habilita servicios y no cambia la shell de login.

## Procedimiento en Arch Linux limpio

```bash
sudo pacman -S --needed git
git clone https://github.com/IsaiasCarrion/dotfiles.git ~/dotfiles
cd ~/dotfiles

./scripts/test.sh                # pruebas aisladas, no tocan $HOME
./scripts/verify.sh --repo       # valida el repositorio
./scripts/install-packages.sh --dry-run
./scripts/deploy-dotfiles.sh --dry-run
./bootstrap.sh                   # o ejecutar install-packages y deploy por separado
```

En Arch sin Omarchy, `bash/.bashrc` salta los `source` de
`/usr/share/omarchy` porque están protegidos con `[[ -r ... ]]`; el resto de las
funciones personales, el paquete `bash-arch`, `git`, `opencode` y `zsh` funcionan
igual. El bootstrap no instala el escritorio: Hyprland/Ghostty/Starship quedan a
cargo de la instalación del usuario.

Despliegue manual equivalente (sin `bootstrap.sh`):

```bash
cd ~/dotfiles
stow -n -v bash bash-arch git opencode zsh
command -v delta && stow -n -v git-delta
stow -v bash bash-arch git opencode zsh
command -v delta && stow -v git-delta
```

`.stowrc` contiene `--no-folding` y `--target=$HOME`, así que `stow` enlaza
archivos individuales y apunta a `$HOME` aunque el repositorio esté clonado en
otra ruta.

## Procedimiento en CachyOS limpio

Los mismos comandos que en Arch Linux. Comprobaciones previas:

```bash
grep -E '^(ID|ID_LIKE)=' /etc/os-release   # ID=cachyos, ID_LIKE=arch
command -v pacman stow git
```

`./bootstrap.sh --dry-run` debe reconocer el sistema como Arch-compatible. No se
toca el kernel de CachyOS ni `cachyos-*`; `hypr` se omite por no ser Omarchy.

## CachyOS con Omarchy

Si la instalación usa las configuraciones de Omarchy (por ejemplo, una imagen o
instalación con `ID=omarchy`), el flujo es el mismo y `hypr` se despliega solo.
Si el sistema se identifica como CachyOS pero tiene los archivos de Omarchy y
querés el override de teclas, pedilo explícitamente:

```bash
./scripts/deploy-dotfiles.sh --dry-run --with-omarchy
./scripts/deploy-dotfiles.sh --with-omarchy
# o
./bootstrap.sh --with-omarchy
```

Sin Omarchy (Hyprland estándar), **no** uses `--with-omarchy`: `bindings.lua`
depende de `o.rebind`, que provee la configuración Lua de Omarchy.
`scripts/ghostty-personal.sh` también asume la configuración de Ghostty de
Omarchy.

## Verificación

```bash
cd ~/dotfiles
./scripts/test.sh
./scripts/verify.sh --repo
./scripts/verify.sh
./scripts/diagnose-system.sh      # solo lectura
```

`verify.sh` comprueba enlaces reales, sintaxis, JSONC, secretos, ausencia de
rutas `/home/<usuario>` en paquetes y scripts, y simula Stow. En un sistema sin
Omarchy, las comprobaciones de Omarchy se marcan como omitidas.

## Retirar un paquete

Stow solo borra los enlaces; los archivos del repositorio quedan intactos:

```bash
cd ~/dotfiles
stow -D -v git
stow -D -v zsh
stow -D -v git-delta
```

No ejecutes `stow -D` sobre `bash` sin restaurar antes tu `~/.bashrc` original;
ver la sección de vuelta atrás de [stow.md](stow.md). Los conflictos que haya
movido `deploy-dotfiles.sh` están en `~/.dotfiles-backup/<timestamp>/` con su
`manifest.txt` y nunca se eliminan automáticamente.

## Fuentes consultadas (2026-12-28)

- GNU Stow 2.4.1 instalado localmente: `stow --help`, comportamiento de
  `.stowrc` con `--target=$HOME` y simulación verificada en `HOME` temporales.
- CachyOS Wiki, <https://wiki.cachyos.org/> (consultada el 2026-12-28):
  CachyOS es una distribución basada en Arch Linux con pacman y repositorios
  propios.
- `/etc/os-release` de la máquina de pruebas (`ID=omarchy`, `ID_LIKE=arch`) y
  `pacman` local para verificar disponibilidad de paquetes.
