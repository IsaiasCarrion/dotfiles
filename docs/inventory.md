# Inventario reproducible — Omarchy 4.6.1

Este documento separa lo que administra Omarchy de lo que agrega este
repositorio y de lo que es estado local. Los manifiestos de `packages/` son la
fuente para instalar; este inventario explica el porqué y qué no debe copiarse.

## Versiones de referencia

| Componente | Versión actual | Origen |
|---|---:|---|
| Omarchy | 4.6.1-1 | sistema |
| Hyprland | 0.57.2-12.1 | Omarchy |
| Ghostty | 1.4.0-2 | Omarchy |
| Bash | 5.3.20 | sistema |
| Zsh | 5.9.2 | sistema |
| GNU Stow | 2.4.1 | instalado por el usuario |
| Git | 2.56.1 | Omarchy |
| GitHub CLI | 2.106.0 | pacman |
| OpenCode | 2.5.1 | pacman |
| Node.js | 26.13.1 | mise de Omarchy |
| uv | 0.13.12 | pacman |
| Starship | 1.27.0 | Omarchy |
| zoxide | 0.10.0 | Omarchy |
| Obsidian | 1.14.4-2 | Omarchy |
| Docker | 29.10.1 | Omarchy |

Las versiones son una foto del equipo actual; `omarchy update` y `pacman -Syu`
son la vía normal de actualización. No se fijan versiones de paquetes del
sistema en el repositorio salvo el plugin de OpenCode.

## 1. Administrado por Omarchy — no copiar ni duplicar

- Hyprland y su configuración base (`/usr/share/omarchy/default/hypr` y
  `/usr/share/omarchy/config/hypr`).
- Tema dinámico, barra y componentes visuales de Omarchy.
- Ghostty: `~/.config/ghostty/config` y el tema en
  `~/.local/state/omarchy/current/theme/ghostty.conf`.
- Starship: `~/.config/starship.toml` y su init de Bash.
- Bash base: `/usr/share/omarchy/default/bash/{env-bootstrap,rc}`.
- Git base: `~/.config/git/config` (identidad y helper de mise).
- OpenCode base: `~/.config/opencode/opencode.json`, `cli.json` y
  `service.json`.
- Docker, `yay`, `mise`, `fzf`, `zoxide`, `starship`, `bat`, `eza`, `fd`,
  `ripgrep`, `tmux`, `Obsidian`, `Ghostty` y las herramientas de terminal que
  ya trae la imagen.
- `gh`, `opencode` y `uv`: en esta instalación vienen de pacman; versiones
  anteriores de Omarchy los declaraban mediante mise.

Los archivos de Omarchy no se enlazan con Stow. El repositorio solo aporta
overrides en los puntos que Omarchy documenta para ello.

## 2. Paquetes Stow de este repositorio

| Paquete | Aporta | Estado |
|---|---|---|
| `bash` | `~/.bashrc`, `~/.bash_profile` | desplegado |
| `bash-arch` | `~/.config/bash/pacman.sh` | desplegado |
| `git` | `~/.gitconfig`, `~/.gitignore_global` | desplegado |
| `opencode` | `~/.config/opencode/{opencode.jsonc,dcp.jsonc,AGENTS.md,opencode.omniroute.example.jsonc}` | desplegado |
| `hypr` | `~/.config/hypr/bindings.lua` (solo overrides personales) | desplegado; específico de Omarchy (`--with-omarchy` fuera de Omarchy) |
| `git-delta` | `~/.config/git/delta.gitconfig` | opcional, no desplegado (falta `delta`) |
| `zsh` | `~/.zshenv`, `~/.zprofile`, `~/.zshrc`, `~/.config/zsh/` | desplegado; independiente de Omarchy y sin cambiar la shell de login |

Compatibilidad Arch/CachyOS/Omarchy, clasificación y pasos desde cero:
[portabilidad.md](portabilidad.md).

`hypr` no contiene `hyprland.lua`, `input.lua`, `looknfeel.lua`, `monitors.lua`
ni los defaults de Omarchy. Solo el archivo de overrides que Omarchy carga
después de sus bindings.

## 3. Agregados personales y métodos de instalación

### Paquetes oficiales

Los manifiestos cubren lo necesario:

- `packages/base.txt`: `stow`, `curl`, `jq`, `7zip`, `unzip`, `zsh`.
- `packages/common.txt`: herramientas de terminal y utilidades (`ripgrep`,
  `fzf`, `fd`, `bat`, `eza`, `zoxide`, `starship`, `tmux`, `neovim`, `tree`,
  `python`, `uv`, `git-delta`, `github-cli`).
- `packages/apps.txt`: `ghostty`, `opencode`, `obsidian`.
- `packages/optional.txt`: `zed`, `go`, `rust`, `podman`, `obs-studio`.

El instalador omite los paquetes que Omarchy ya provee y las herramientas de
mise (`gh`, `opencode`, `uv`, `node`), para no crear copias en pacman.

```bash
./scripts/install-packages.sh --dry-run
./scripts/install-packages.sh
./scripts/install-packages.sh --with-optional
```

### OpenCode

- Plugin único: `@tarquinen/opencode-dcp@3.2.0`, declarado en
  `opencode/.config/opencode/opencode.jsonc`.
- Configuración: `opencode/.config/opencode/dcp.jsonc` con `enabled: true` y
  `autoUpdate: false`.
- `opencode-ponytail@4.7.3` es V1-only y **no** se usa en V2.
- No hay otros plugins declarados en la configuración global.
- La caché del plugin vive en
  `~/.cache/opencode/npm/@tarquinen/opencode-dcp@3.2.0`; no se versiona.

### Herramientas opcionales con script

| Herramienta | Script | Requiere |
|---|---|---|
| Addy skills | `scripts/install-addy-skills.sh` | red, revisión del commit |
| Graphify | `scripts/install-graphify.sh` | `uv`; descarga una herramienta |
| NetBird | `scripts/install-netbird.sh` | AUR (`yay`/`paru`) |
| Ghostty personal | `scripts/ghostty-personal.sh` | Ghostty de Omarchy |

No se ejecutan automáticamente durante el bootstrap.

## 4. Configuración manual / autenticación

Estos elementos no se versionan y requieren acción humana:

- `gh auth login` (token en keyring; nunca en el repo).
- Proveedores y claves de OpenCode (usar `{env:...}` o `{file:...}`).
- Claves SSH/GPG y `~/.ssh/config`.
- Vaults y workspace de Obsidian.
- Cuenta de NetBird y sus setup keys.
- Addy skills: revisar el commit antes de instalar.
- Graphify: revisar el instalador y la versión.

## 5. Estado local que nunca se versiona

- `~/.config/opencode/service.json`, `auth.json`, sesiones y caché.
- `~/.cache/opencode/`, `~/.local/share/opencode/`.
- `~/.ssh/`, `~/.gnupg/`, historiales de shell.
- `~/.config/obsidian/` y los vaults.
- `~/.dotfiles-backup/` y cualquier backup de historial.
- `*.local`, `.env*`, claves, tokens y archivos de autenticación.

## 6. Reproducción mínima

```bash
git clone https://github.com/IsaiasCarrion/dotfiles.git ~/dotfiles
cd ~/dotfiles
./bootstrap.sh --dry-run
./bootstrap.sh
gh auth login
opencode   # primera ejecución: descarga DCP si falta
```

`bootstrap.sh` no instala automáticamente los módulos opcionales ni modifica
autenticación. Ver [reinstall.md](reinstall.md) para el flujo completo.
