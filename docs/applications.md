# Aplicaciones y paquetes

Reglas obligatorias: [`../AGENTS.md`](../AGENTS.md). Mapa técnico:
[architecture.md](architecture.md). Estado real: [inventory.md](inventory.md).

## Manifiestos

Los paquetes se declaran en `packages/` y se instalan sólo si faltan:

- `packages/base.txt`: `stow`, `git`, `curl`, `jq`, `7zip`, `unzip`, `zsh`.
- `packages/common.txt`: `bash-completion`, `ripgrep`, `fzf`, `fd`, `bat`,
  `eza`, `zoxide`, `starship`, `tmux`, `neovim`, `tree`, `python`,
  `git-delta`, `github-cli`, `uv`, `mise`, `rust`, `podman`,
  `git-filter-repo`.
- `packages/apps.txt`: `ghostty`, `opencode`, `obsidian`.
- `packages/optional.txt`: `zed`, `go`, `obs-studio`.

Los paquetes solicitados para el entorno (`mise`, `uv`, `tmux`, `neovim`,
`git-delta`, `rust`, `podman`, `git-filter-repo`, `zsh`, `starship`, `zoxide`,
`fzf`, `git`, `ghostty` y `stow`) están declarados en los manifiestos y
disponibles en los repositorios oficiales configurados. `scripts/test.sh`
comprueba ambos hechos con `pacman`.

## Instalador integral

`./install` es la entrada recomendada y no requiere ejecutar manualmente una
colección de scripts:

```bash
./install --help
./install --dry-run
./install
./install --with-hypr
```

Fases reales:

1. Detecta Arch Linux o derivado compatible mediante `/etc/os-release` y
   comprueba `pacman`.
2. Calcula los paquetes faltantes de `base.txt`, `common.txt` y `apps.txt` y
   valida su disponibilidad con `pacman -Si`.
3. Si faltan paquetes, explica que `pacman -Syu` actualiza el sistema completo
   y pide confirmación antes de ejecutarlo; luego instala los faltantes con
   `sudo pacman -S --needed -- ...`. No usa `--noconfirm` ni AUR. Si Pacman
   falla, detiene el flujo antes del despliegue.
4. Respalda conflictos de `$HOME` mediante `deploy-dotfiles.sh --backup-only`.
5. Prepara directorios locales sin inventar ni sobrescribir archivos privados.
6. Despliega `home` y `.config` con GNU Stow; `hypr` sólo con `--with-hypr`.
7. Ejecuta `scripts/verify.sh` (o `--repo` en `--dry-run`).

El instalador es idempotente: omite paquetes instalados y enlaces ya correctos.
`./bootstrap.sh` y `scripts/deploy-dotfiles.sh` conservan su comportamiento de
simulación por defecto. `scripts/install-packages.sh` sigue disponible como
instalador manual de paquetes; tampoco usa `--noconfirm`.

## Aplicaciones principales

| Aplicación | Paquete | Configuración en el repo | Notas |
|---|---|---|---|
| Ghostty | `ghostty` | `.config/ghostty/config.ghostty`, `assets/ghostty/dankcolors` | Terminal; tema activo local fuera de Stow y respaldo copiado si falta |
| Zsh | `zsh` | `home/.zshenv`, `.zprofile`, `.zshrc`, `.config/zsh/` | Shell interactivo modular |
| Starship | `starship` | `.config/starship.toml` | Prompt; inicialización condicional en Zsh |
| Zoxide | `zoxide` | sin archivo propio | Base en `$XDG_DATA_HOME` |
| fzf | `fzf` | sin archivo propio | Integración condicional con TTY |
| Git | `git` | `home/.gitconfig`, `home/.gitignore_global` | Identidad privada en `~/.gitconfig.local` |
| delta | `git-delta` | `.config/git/delta.gitconfig` | Opcional; se omite si `delta` no existe |
| OpenCode | `opencode` | `.config/opencode/` | Runtime y `service.json` fuera del repo |
| Obsidian | `obsidian` | sin configuración versionada | Instalable desde `apps.txt` |

## Herramientas opcionales

- **Zed** (`zed`): opcional en `packages/optional.txt`.
- **Go y Rust**: toolchains opcionales (`go`, `rust`).
- **Podman**: runtime de contenedores sin root.
- **OBS Studio** (`obs-studio`): aplicación creativa opcional.
- **Docker**: si está instalado, queda fuera del repositorio; no se habilita ni
  configura automáticamente.
- **NetBird**: instalador AUR separado (`scripts/install-netbird.sh`), nunca
  ejecutado por el bootstrap.
- **Graphify**: instalador opcional con uv/pipx
  (`scripts/install-graphify.sh`).
- **Skills de Addy**: instalador opcional con commit fijado
  (`scripts/install-addy-skills.sh`).

## Actualizaciones

Las actualizaciones completas del sistema usan `sudo pacman -Syu`. `./install`
puede solicitarla explícitamente cuando faltan paquetes, explica que actualiza
todo el sistema y requiere confirmación; nunca usa `--noconfirm`, no instala
desde AUR y no se ejecuta durante las pruebas. El shell de login queda fuera
del instalador.
