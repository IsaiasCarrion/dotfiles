# dotfiles — Arch Linux / CachyOS + Ghostty + Zsh + Stow

Configuración personal para **Arch Linux** (validada en **CachyOS**), con
**Ghostty** como terminal, **Zsh** como shell interactivo modular y **GNU Stow**
para el despliegue de enlaces individuales.

> **Estado:** la fuente de verdad está centralizada en `~/dotfiles/home/` y
> `~/dotfiles/.config/`. Reglas obligatorias para agentes:
> [AGENTS.md](AGENTS.md). Mapa técnico: [docs/architecture.md](docs/architecture.md).
> Estado verificado: [docs/inventory.md](docs/inventory.md). El escritorio
> gráfico, el tema activo generado y el shell de login quedan fuera de este
> repositorio; Ghostty conserva un respaldo versionado del tema.

## Arquitectura

```text
~/dotfiles/
├── .stowrc                       # --no-folding + --target=$HOME
├── home/                         # paquete Stow -> $HOME
│   ├── .bash_profile
│   ├── .bashrc
│   ├── .gitconfig
│   ├── .gitignore_global
│   ├── .zshenv                   # entorno no interactivo
│   ├── .zprofile                 # login (umask)
│   └── .zshrc                    # Zsh interactivo modular
├── .config/                      # paquete Stow -> ~/.config
│   ├── bash/pacman.sh            # integración condicional de pacman
│   ├── ghostty/
│   │   ├── config.ghostty        # configuración canónica de Ghostty
│   │   └── personal.conf         # fragmento auxiliar local
│   ├── git/delta.gitconfig       # opcional; solo si delta existe
│   ├── hypr/bindings.lua         # opcional; solo con --with-hypr
│   ├── opencode/                 # configuración canónica de OpenCode
│   ├── starship.toml             # configuración canónica de Starship
│   └── zsh/                      # módulos, aliases, funciones, integraciones
├── install                       # instalador integral (paquetes, backup, Stow, verificación)
├── assets/ghostty/dankcolors     # respaldo del tema si falta el archivo local
├── opencode/                     # paquete legado; no se despliega ni modifica
├── .agents/skills/               # skills del repositorio (documentación ES)
├── docs/                         # documentación técnica en español
├── scripts/                      # despliegue, verificación, pruebas y utilidades
├── packages/                     # manifiestos de paquetes Arch
├── AGENTS.md
└── README.md
```

## Instalación integral

`./install` es el punto de entrada idempotente para Arch Linux y derivados.
Orquesta detección del sistema, paquetes faltantes, Pacman, respaldo de
conflictos, preparación local, despliegue Stow y validación final:

```bash
cd ~/dotfiles
./install --help
./install --dry-run          # simula todo; no usa Pacman ni modifica $HOME
./install                    # aplicación real, con confirmaciones y sudo
./install --with-hypr        # incluye el módulo opcional de Hyprland
```

- Los paquetes requeridos se declaran en `packages/` e incluyen `stow`, `git`,
  `zsh`, `starship`, `zoxide`, `fzf`, `ghostty`, `mise`, `uv`, `tmux`,
  `neovim`, `git-delta`, `rust`, `podman` y `git-filter-repo`.
- Si faltan paquetes, verifica su disponibilidad en repositorios oficiales y
  explica que `pacman -Syu` actualiza el sistema completo. Pide confirmación
  antes de actualizar; no usa `--noconfirm` ni AUR.
- Si Pacman falla, se detiene antes del despliegue. Los paquetes ya instalados
  no se reinstalan.
- Preserva configuraciones locales y runtime; `hypr/` queda fuera salvo
  `--with-hypr` y `git/delta.gitconfig` se omite si falta `delta`.

Detalle de fases y recuperación en
[docs/architecture.md](docs/architecture.md#instalador-integral-install) y
[docs/applications.md](docs/applications.md#instalador-integral).

### Stow en dos invocaciones

```bash
cd ~/dotfiles

# Simulación (comportamiento por defecto)
./scripts/deploy-dotfiles.sh

# Aplicación real: respalda conflictos y crea los enlaces
./scripts/deploy-dotfiles.sh --apply --yes

# Incluir el módulo opcional de Hyprland
./scripts/deploy-dotfiles.sh --apply --yes --with-hypr
```

- `home/` se despliega en `$HOME` usando `.stowrc`.
- `.config/` se despliega en `$HOME/.config` con `-t "$HOME/.config"`.
- `--no-folding` garantiza enlaces individuales y directorios reales en
  `$HOME`; `service.json` y otros archivos runtime quedan fuera del repositorio.
- Exclusión por defecto: `hypr/` (se habilita con `--with-hypr`) y
  `git/delta.gitconfig` si el binario `delta` no está instalado. Patrones
  anclados validados con GNU Stow 2.4.1.
- El script nunca usa `stow --adopt`. Los conflictos se mueven a
  `~/.dotfiles-backup/<timestamp>/` con `manifest.sha256` verificado.
- `--apply` y `--with-hypr` también están disponibles en `./bootstrap.sh`
  (por defecto el bootstrap simula).

## Zsh, Bash y prompt

- Zsh modular en `.config/zsh/` (aliases, functions, integrations, config) y
  archivos de inicio en `home/`.
- El shell de login configurado es Zsh; Ghostty ejecuta
  `/usr/bin/zsh -l`.
- Starship se inicializa una vez en `.config/zsh/config/prompt.zsh`, solo si
  el binario existe; Zoxide, fzf y los plugins se cargan condicionalmente sin
  frameworks. El fallback es el prompt nativo de Zsh.
- Bash carga condicionalmente Starship/Zoxide/fzf y el fragmento
  `.config/bash/pacman.sh`.
- Validar Starship sin abrir editor:
  `VISUAL=cat EDITOR=cat timeout 10 starship config`.

## Ghostty

- Configuración canónica: `.config/ghostty/config.ghostty`.
- El tema activo `dankcolors` vive en `~/.config/ghostty/themes/dankcolors`,
  fuera de Stow. El repositorio guarda un respaldo en
  `assets/ghostty/dankcolors`; el despliegue lo copia como archivo regular sólo
  si falta y nunca sobrescribe un tema local existente.
- `.config/ghostty/personal.conf` es un fragmento auxiliar para un archivo
  local `~/.config/ghostty/config` editado por `scripts/ghostty-personal.sh`;
  no es la configuración activa.
- Validación: `ghostty +validate-config`.

## Backups y rollback

Los backups viven fuera del repositorio en `~/.dotfiles-backup/<timestamp>/`
con permisos `700`, manifiesto SHA-256 y verificación previa.

| Backup | Contenido |
|---|---|
| `20261228-160452` | backup completo anterior del sistema; se conserva intacto |
| `20261230-071537-task06-docs` | documentación previa a la auditoría Tarea 06 |
| `20261230-074646-task05-alineacion` | estado previo a la Tarea 05: árbol de trabajo, archivos locales de `$HOME` y metadatos |
| `20261230-080316` | archivos locales de `$HOME` en conflicto con Stow, respaldados durante el despliegue real; `LATEST` apunta aquí |
| `20261230-090152-task05c-files` | archivos editados al inicio de la Tarea 05C; manifiesto SHA-256 verificado |
| `20261230-092452-task05c-pre-filter-worktree` | archivos de trabajo (sin `.git` ni historia) previos al saneamiento Git; manifiesto SHA-256 verificado |
| `20261231-221159-task-master-audit` | scripts y documentación previos a la auditoría del 2026-12-31; manifiesto SHA-256 verificado |
| `20261231-221342-task-master-gitconfig` | `home/.gitconfig` y `scripts/test.sh` previos a retirar la identidad Git del repositorio; manifiesto SHA-256 verificado |
| `20261231-233511-task-ghostty-portability` | scripts, configuración de Ghostty y documentación previos al respaldo versionado del tema; manifiesto SHA-256 verificado |
| `20261231-234215-task-eof-whitespace` | `home/.bash_profile`, `home/.bashrc` y `home/.zshrc` antes de quitar líneas vacías finales; manifiesto SHA-256 verificado |

Para retirar los enlaces gestionados, preservando el contenido del repositorio:

```bash
cd ~/dotfiles
stow -D -v home
stow -D -v --ignore='^hypr($|/)' --ignore='^git/delta\.gitconfig$' \
  -t "$HOME/.config" .config
```

Detalle completo en [docs/stow.md](docs/stow.md).

## Documentación

- [AGENTS.md](AGENTS.md): reglas operativas obligatorias.
- [docs/architecture.md](docs/architecture.md): mapa técnico vigente.
- [docs/inventory.md](docs/inventory.md): inventario y estado verificado.
- [docs/stow.md](docs/stow.md): despliegue, exclusiones y rollback.
- [docs/applications.md](docs/applications.md): paquetes y aplicaciones.
- [docs/ghostty.md](docs/ghostty.md): Ghostty, tema local y respaldo versionado.
- [docs/opencode.md](docs/opencode.md): configuración de OpenCode.
- [docs/portabilidad.md](docs/portabilidad.md): portabilidad Arch/CachyOS.
- [docs/cachyos-niri.md](docs/cachyos-niri.md): entorno local y límites.
- [docs/arch-linux.md](docs/arch-linux.md): qué administra el sistema.
- [docs/post-install.md](docs/post-install.md): tareas posteriores a la instalación.
- [docs/reinstall.md](docs/reinstall.md): reinstalación limpia.

## Límites actuales

- El entorno de validación es CachyOS (Arch-compatible); no se probaron todas
  las variantes de Arch Linux.
- Las credenciales AWS revocadas se reemplazaron en la **historia local** de
  Git por `REDACTED_REVOKED_AWS_CREDENTIAL` mediante `git-filter-repo`; la
  verificación sobre commits y todos los objetos no encuentra coincidencias
  `AKIA`. La limpieza local no alcanza remotos, forks ni clones; `origin`
  conserva su URL configurada y se publica con push normal sin force.
- El instalador integral está validado con `./install --dry-run` y con dos
  ejecuciones completas en un `HOME` temporal vacío; en la auditoría del
  2026-12-31 todos los paquetes requeridos de `base`, `common` y `apps` están
  instalados (incluidos `git-delta`, `git-filter-repo`, `uv`, `mise`, `rust`,
  `podman` y `opencode`). No se ejecutó `./install` real sobre el sistema ni se
  modificaron paquetes.
- `scripts/test.sh` es offline: no descarga ni compila herramientas. Si falta
  una herramienta, la prueba se informa como `NOT TESTED` (en esta validación
  solo ShellCheck).
- `delta` está instalado y `git/delta.gitconfig` está enlazado; si faltara,
  el despliegue lo omitiría automáticamente.
- La identidad Git no se versiona: `home/.gitconfig` no fija `user.name` ni
  `user.email`; la configuración local va en `~/.gitconfig.local`.
- Las configuraciones del escritorio gráfico y los archivos generados por
  aplicaciones quedan fuera de Stow.
