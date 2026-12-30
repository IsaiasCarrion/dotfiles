# Inventario y estado verificado

> Estado verificado: **2026-12-30**. Reglas obligatorias:
> [`../AGENTS.md`](../AGENTS.md). Mapa técnico vigente:
> [architecture.md](architecture.md). Contexto del entorno:
> [cachyos-niri.md](cachyos-niri.md).

Este documento resume qué está versionado, desplegado y presente en el equipo,
y qué queda fuera del repositorio. Los manifiestos de `packages/` son la fuente
de los paquetes requeridos; `./install` los consume de forma idempotente. La
Tarea 05C validó `./install --dry-run` sin ejecutar Pacman real y saneó la
historia local de Git.

## Versiones verificadas en el equipo

| Componente | Versión / estado | Origen |
|---|---|---|
| Sistema | CachyOS rolling, kernel `7.4.0-6-cachyos`, `x86_64` | sistema |
| Niri | activo; configuración fuera de Stow | sistema |
| greetd | activo; configuración fuera del repositorio | sistema |
| Ghostty | `1.4.0-2.1` | pacman |
| Bash | `5.3.20-3` | pacman |
| Zsh | `5.9.3-2` (shell de login `/usr/bin/zsh`) | pacman |
| GNU Stow | `2.4.1-1` | pacman |
| Git | `2.98.0-2` | pacman |
| GitHub CLI (`gh`) | `2.108.0-1`, `gh auth status` correcto | pacman |
| OpenCode | `v2.6.7` | binario local `~/.opencode/bin/opencode` |
| Starship | `1.28.1-1.1` | pacman |
| zoxide | `0.11.0-1.1` | pacman |
| fzf | `0.77.0-1.1` | pacman |
| zsh-autosuggestions | `0.7.1-1` | pacman |
| zsh-syntax-highlighting | `0.8.0-2` | pacman |
| bat | `0.27.0-1.1` | pacman |
| Obsidian | `1.16.2-1` | pacman |
| Docker | `1:29.10.2-1.1` | pacman |
| Go | `2:1.27.5-1` | pacman |
| `mise`, `uv`, `tmux`, `neovim`, `git-delta`, `rust`, `podman`, `git-filter-repo` | no instalados vía pacman; disponibles en repositorios oficiales | — |

No se fijan versiones de paquetes del sistema en el repositorio ni plugins
externos de OpenCode. Las actualizaciones del sistema no forman parte de este
flujo.

## 1. Paquetes Stow y estado de despliegue

| Paquete | Contenido versionado | Target | Estado real observado |
|---|---|---|---|
| `home` | `.bashrc`, `.bash_profile`, `.gitconfig`, `.gitignore_global`, `.zshenv`, `.zprofile`, `.zshrc` | `$HOME` | Los 7 archivos están enlazados individualmente al repositorio. |
| `.config` | `bash/pacman.sh`, `ghostty/{config.ghostty,personal.conf}`, `git/delta.gitconfig`, `hypr/bindings.lua`, `opencode/`, `starship.toml`, `zsh/` | `$HOME/.config` | Enlazados: `bash/pacman.sh`, `ghostty/config.ghostty`, `ghostty/personal.conf`, `opencode/` (4 archivos), `starship.toml` y `zsh/` (26 archivos). Omitidos: `git/delta.gitconfig` (delta ausente) y `hypr/bindings.lua` (opcional, no habilitado). |
| `opencode` (legado) | `opencode/.config/opencode/` histórico | — | No desplegado; legado inactivo e intacto. |

`deploy-dotfiles.sh` simula por defecto y solo aplica con `--apply`. Omite
`hypr/` salvo `--with-hypr` y omite `git/delta.gitconfig` si falta `delta`. El
paquete legado `opencode/` nunca se despliega. No se usa `stow --adopt`; los
conflictos se respaldan antes de desplegar.

Detalle de Stow, rollback y exclusiones: [stow.md](stow.md) y
[architecture.md](architecture.md#3-arquitectura-de-despliegue).

```text
~/.zshenv, ~/.zprofile, ~/.zshrc, ~/.bashrc, ~/.bash_profile,
~/.gitconfig, ~/.gitignore_global -> ~/dotfiles/home/...
~/.config/starship.toml          -> ~/dotfiles/.config/starship.toml
~/.config/bash/pacman.sh         -> ~/dotfiles/.config/bash/pacman.sh
~/.config/ghostty/config.ghostty -> ~/dotfiles/.config/ghostty/config.ghostty
~/.config/ghostty/personal.conf  -> ~/dotfiles/.config/ghostty/personal.conf
~/.config/zsh/... (26 enlaces)   -> ~/dotfiles/.config/zsh/...
~/.config/opencode/{AGENTS.md,opencode.jsonc,dcp.jsonc,examples/opencode.omniroute.jsonc}
                                 -> ~/dotfiles/.config/opencode/...
```

El instalador integral `./install` reutiliza este mismo despliegue: primero
respalda conflictos con `deploy-dotfiles.sh --backup-only`, prepara directorios
locales y luego ejecuta Stow. No se volvió a desplegar ni se reemplazaron
enlaces válidos durante la Tarea 05C.

`~/.config/opencode/service.json` sigue siendo un archivo regular local de modo
`600`, ajeno a Stow; solo se verificaron sus metadatos, nunca su contenido.

## 2. Integraciones Zsh (estado actual)

No se usa Oh My Zsh, Prezto, Zinit, Antidote ni otro framework. La carga está
centralizada en `.config/zsh/integrations/tools.zsh` y es condicional.

| Componente | Estado | Ubicación / carga | Notas |
|---|---|---|---|
| Completions nativos | activo | `.config/zsh/config/completion.zsh` | `compinit` una sola vez con caché en `.cache/zsh` |
| `zsh-autosuggestions` | instalado `0.7.1-1` | `/usr/share/zsh/plugins/zsh-autosuggestions/` | Se carga si existe; sugerencias basadas en historial |
| `zsh-syntax-highlighting` | instalado `0.8.0-2` | `/usr/share/zsh/plugins/zsh-syntax-highlighting/` | Se carga último si existe para envolver widgets |
| `fzf` | instalado `0.77.0-1.1` | `/usr/share/fzf/{key-bindings,completion}.zsh` | Solo con TTY; sin TTY no registra widgets |
| `zoxide` | instalado `0.11.0-1.1` | `zoxide init zsh` en `tools.zsh` | `z`/`zi`, un único `__zoxide_hook`; falla silenciosamente si falta el binario |
| `starship` | instalado `1.28.1-1.1` | `.config/zsh/config/prompt.zsh` | Init única y condicional; fallback nativo si falta el binario |
| `mise` | no instalado | Bloque condicional en `tools.zsh` | No requerido por la configuración actual |
| `bat` | instalado `0.27.0-1.1` | `BAT_THEME` por defecto en `tools.zsh` | Solo define tema si no está fijado |

Starship: configuración canónica `.config/starship.toml`, enlazada en
`~/.config/starship.toml`. Validada con
`VISUAL=cat EDITOR=cat timeout 10 starship config` (rc=0). Zoxide: base en
`$XDG_DATA_HOME`; las pruebas de runtime usan un `HOME` temporal.

## 3. Archivos locales y estado generado fuera de Git

### Configuración externa y runtime

- Niri: configuración y archivos generados del entorno gráfico local, fuera de
  Stow y del repositorio.
- greetd: configuración del sistema y backup fuera del repositorio.
- Tema local de Ghostty: `~/.config/ghostty/themes/dankcolors`, fuera de Stow
  y del repositorio. `config.ghostty` lo referencia como `theme = dankcolors`.
- OpenCode: `~/.config/opencode/service.json` (modo `600`), autenticación,
  sesiones, logs, caché y skills locales. No leer, copiar ni versionar.
- `~/.config/gh/`, `~/.hermes/`, `~/.opencode/` y `~/Documents/AI-RAG/`
  permanecen fuera del repositorio y no se modificaron.
- `~/.gitconfig.local`, `~/.config/zsh/local.zsh` y `~/.bashrc.local` son
  privados y no se versionan. No había identidad Git configurada en el entorno
  al validar; no se inventó ni se escribió una identidad.

### Datos que nunca se versionan

- `~/.config/opencode/service.json`, `auth.json`, sesiones, logs y caché.
- `~/.cache/opencode/`, `~/.local/share/opencode/`.
- `~/.ssh/`, `~/.gnupg/`, historiales de shell, `~/.config/zsh/local.zsh`.
- `~/.config/obsidian/`, vaults y workspace de Obsidian.
- `~/.dotfiles-backup/`, `*.local`, `.env*`, claves, tokens y credenciales.
- Bases de datos de Zoxide y estado runtime de herramientas.

## 4. Paquetes e instaladores

Manifiestos en `packages/`:

- `packages/base.txt`: `stow`, `git`, `curl`, `jq`, `7zip`, `unzip`, `zsh`.
- `packages/common.txt`: `bash-completion`, `ripgrep`, `fzf`, `fd`, `bat`,
  `eza`, `zoxide`, `starship`, `tmux`, `neovim`, `tree`, `python`,
  `git-delta`, `github-cli`, `uv`, `mise`, `rust`, `podman`,
  `git-filter-repo`.
- `packages/apps.txt`: `ghostty`, `opencode`, `obsidian`.
- `packages/optional.txt`: `zed`, `go`, `obs-studio`.

Estado comprobado con `pacman`:

- Instalados: `zsh`, `starship`, `zoxide`, `fzf`, `git`, `ghostty`, `stow`,
  `obsidian` y las dependencias base del entorno.
- Faltantes en manifiestos: `mise`, `uv`, `tmux`, `neovim`, `git-delta`,
  `rust`, `podman`, `git-filter-repo` y el paquete `opencode` (el comando
  `opencode` existe como binario local `~/.opencode/bin/opencode`).
- Todos los paquetes de los manifiestos existen en los repositorios oficiales
  configurados (`pacman -Si`), sin usar AUR.

`./install` es el instalador integral:

```bash
./install --help
./install --dry-run
./install
./install --with-hypr
```

Detecta Arch/CachyOS, calcula faltantes, valida disponibilidad oficial, pide
confirmación antes de `pacman -Syu` (que actualiza el sistema completo), instala
solo faltantes con `sudo pacman -S --needed -- ...` sin `--noconfirm`, respalda
conflictos, prepara directorios locales, despliega con Stow y valida con
`verify.sh`. Si Pacman falla, se detiene antes del despliegue. En `--dry-run` no
ejecuta Pacman ni modifica `$HOME`; dos ejecuciones consecutivas producen la
misma salida.

Durante la Tarea 05C no se ejecutó `./install` en modo real ni se instalaron
paquetes en el sistema: la autenticación `sudo` no es interactiva en este
entorno. `git-filter-repo` se incorporó al mecanismo y se usó para el
saneamiento desde el paquete oficial Extra `2.47.0-3` con SHA-256 verificado.
`bootstrap.sh`, `scripts/bootstrap.sh`, `scripts/install-packages.sh` y los
instaladores opcionales (`install-netbird.sh`, `install-addy-skills.sh`,
`install-graphify.sh`) tampoco se ejecutaron sobre el sistema real.
Clasificación y riesgos en [architecture.md](architecture.md#7-scripts).

## 5. OpenCode

- Configuración canónica: `~/dotfiles/.config/opencode/`, enlazada
  individualmente en `~/.config/opencode/`.
- `AGENTS.md`: reglas globales breves equivalentes a Ponytail Lite.
- `opencode.jsonc`: límites de salida de herramientas, compactación, watcher y
  permisos; sin modelo fijado ni plugins externos declarados.
- `dcp.jsonc`: propuesta inactiva de DCP; no se carga mientras no se declare el
  plugin en `opencode.jsonc`.
- `examples/opencode.omniroute.jsonc`: ejemplo no activo; usa
  `{env:OMNIROUTE_API_KEY}`.
- `~/dotfiles/opencode/.config/opencode/` es legado histórico no activo; no
  desplegar, modificar ni copiar desde allí.
- AI-RAG (`~/Documents/AI-RAG/`) es independiente y no se carga globalmente.

Detalle: [opencode.md](opencode.md) y [architecture.md](architecture.md#opencode).

## 6. Configuración manual y autenticación

No se versionan y requieren acción humana:

- `gh auth login` (token en keyring). Al validar, `gh auth status` respondió
  correctamente sin exponer credenciales.
- Proveedores y claves de OpenCode (usar `{env:...}` o `{file:...}`).
- Claves SSH/GPG y `~/.ssh/config`.
- Vaults de Obsidian, cuenta/setup keys de NetBird.
- Revisión del commit antes de instalar Addy skills o Graphify.
- Identidad Git en `~/.gitconfig.local` si se desea fijar nombre y correo.
- Autenticación `sudo` para ejecutar `./install` en modo real e instalar los
  paquetes faltantes.

## 7. Validación de referencia

```bash
cd ~/dotfiles
./install --dry-run
./scripts/test.sh
./scripts/verify.sh --repo
./scripts/verify.sh
```

Resultados de la validación del 2026-12-30:

- `bash -n` y `zsh -n`: sin errores.
- `git diff --check`: sin errores.
- `./install --dry-run`: rc=0; dos ejecuciones consecutivas con salida idéntica
  y sin crear archivos ni enlaces en `$HOME`; `--with-hypr` incluye el módulo
  opcional en simulación.
- `./scripts/test.sh`: **152 pasaron, 0 fallaron, 1 omitida** (ShellCheck no
  instalado).
- `./scripts/verify.sh --repo`: pasa, 0 omitidas; la advertencia de credenciales
  AWS desapareció y muestra `Sin patrón de clave AWS en la historia de Git`.
- `./scripts/verify.sh`: pasa con el despliegue real; valida enlaces, sistema,
  Starship, aplicaciones, Ghostty y OpenCode.
- Saneamiento Git: `git-filter-repo` reemplazó coincidencias por
  `REDACTED_REVOKED_AWS_CREDENTIAL`; `git reflog expire` y `git gc --prune=now`
  limpiaron objetos; `git fsck --full` pasa; el escaneo de los 79 commits
  alcanzables y de todos los objetos del repositorio da 0 coincidencias `AKIA`.
  HEAD actual: `0456ebb71df8ad89be38269673b3967d685ab8ee`.
- Navegación, autoload y aliases Zsh, `.bashrc` y `pacman.sh` cargan sin errores
  en el `$HOME` real; `ghostty +validate-config` y `starship config` pasan.

`verify.sh --repo` no valida enlaces reales, Starship ni aplicaciones
instaladas; `verify.sh` completo sí lo hace. El remoto `origin` conserva su URL
configurada; no se ejecutó `fetch`, `push` ni se modificó el servidor externo.
La limpieza local no alcanza remotos, forks ni clones externos.

## 8. Backups

Los backups viven fuera del repositorio en `~/.dotfiles-backup/`:

| Backup | Contenido |
|---|---|
| `20261228-154007` | estado previo de una fase anterior; intacto |
| `20261228-160452` | estado completo anterior; manifiesto verificado |
| `20261230-071537-task06-docs` | documentación previa a la auditoría Tarea 06 |
| `20261230-074646-task05-alineacion` | estado previo a la Tarea 05: árbol de trabajo, archivos locales de `$HOME` y metadatos |
| `20261230-080316` | archivos locales de `$HOME` en conflicto con Stow durante el despliegue real; manifiesto SHA-256 verificado |
| `20261230-090152-task05c-files` | archivos editados al inicio de la Tarea 05C; manifiesto SHA-256 verificado |
| `20261230-092452-task05c-pre-filter-worktree` | archivos de trabajo (sin `.git` ni historia) previos al saneamiento Git; manifiesto SHA-256 verificado |

`LATEST` apunta a `20261230-080316`, el último backup verificado del despliegue.
Los backups de fases previas se conservan sin modificar; el snapshot previo al
saneamiento Git contiene solo archivos de trabajo y metadatos, nunca historia,
bundles ni mirrors.
