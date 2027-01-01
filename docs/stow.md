# GNU Stow: arquitectura centralizada, despliegue y rollback

Reglas obligatorias: [`../AGENTS.md`](../AGENTS.md). Mapa técnico:
[architecture.md](architecture.md). Estado real: [inventory.md](inventory.md).

## Principio

Los archivos desplegados son **enlaces simbólicos individuales** creados por
GNU Stow. La fuente de verdad está en `~/dotfiles/`.

```text
~/dotfiles/
├── .stowrc                 # --no-folding y --target=$HOME
├── home/                   # paquete Stow -> $HOME
│   ├── .bash_profile
│   ├── .bashrc
│   ├── .gitconfig
│   ├── .gitignore_global
│   ├── .zshenv
│   ├── .zprofile
│   └── .zshrc
└── .config/                # paquete Stow -> ~/.config/<app>
    ├── bash/pacman.sh
    ├── ghostty/
    │   ├── config.ghostty
    │   └── personal.conf
    ├── git/delta.gitconfig
    ├── hypr/bindings.lua
    ├── opencode/
    │   ├── AGENTS.md
    │   ├── dcp.jsonc
    │   ├── examples/opencode.omniroute.jsonc
    │   └── opencode.jsonc
    ├── starship.toml
    └── zsh/
        ├── aliases/
        ├── config/
        ├── functions/
        ├── integrations/
        └── local.zsh.example
```

`~/.dotfiles-backup/` está fuera del repositorio y nunca se versiona.

## Dos invocaciones Stow

GNU Stow no administra archivos sueltos en la raíz del *stow dir* y los
paquetes son directorios de primer nivel. Por eso:

| Paquete | Stow dir | Target | Resultado |
|---|---|---|---|
| `home` | `~/dotfiles` | `$HOME` (desde `.stowrc`) | `~/.bashrc`, `~/.bash_profile`, `~/.gitconfig`, `~/.gitignore_global`, `~/.zshenv`, `~/.zprofile`, `~/.zshrc` |
| `.config` | `~/dotfiles` | `~/.config` explícito | `~/.config/{bash,ghostty,git,hypr,opencode,zsh}/...` y `~/.config/starship.toml` |

`stow -t "$HOME" .config` enlazaría el contenido en `~/bash`, `~/zsh`, etc.,
por eso `.config` usa target `~/.config`. No se crean capas adicionales: cada
archivo queda como enlace individual dentro de su aplicación.

## Contrato de despliegue

`scripts/deploy-dotfiles.sh` **simula por defecto** y sólo modifica el sistema
con `--apply`:

```bash
cd ~/dotfiles

# Simulación: lista conflictos y muestra la simulación de Stow
./scripts/deploy-dotfiles.sh
./scripts/deploy-dotfiles.sh --dry-run

# Aplicación real (sólo tras revisar y contar con autorización)
./scripts/deploy-dotfiles.sh --apply
./scripts/deploy-dotfiles.sh --apply --yes

# Incluir el módulo opcional de Hyprland
./scripts/deploy-dotfiles.sh --apply --yes --with-hypr
```

Opciones:

- `--apply`: mueve conflictos al backup y ejecuta Stow real.
- `--dry-run`: fuerza simulación (comportamiento por defecto).
- `--yes`, `-y`: no pide confirmación al respaldar conflictos.
- `--with-hypr`: incluye `.config/hypr/bindings.lua`; sin la opción se omite.
- `--backup-only`: detecta y respalda conflictos sin ejecutar Stow; lo usa
  `./install` para separar el respaldo del despliegue.
- `-h`, `--help`: ayuda en español.

Exclusiones validadas con GNU Stow 2.4.1 (patrones anclados):

```text
--ignore=^hypr($|/)
--ignore=^git/delta\.gitconfig$
```

`git/delta.gitconfig` se omite automáticamente si `delta` no está instalado,
para no romper `git` como pager. El paquete legado `opencode/` de la raíz nunca
se despliega.

### Conflictos y backups

Si existen archivos reales o enlaces ajenos en el destino:

1. La simulación los lista y no modifica nada.
2. Con `--apply`, se pide confirmación salvo `--yes`.
3. Se crea `~/.dotfiles-backup/<timestamp>/` con permisos `700`.
4. Se mueven los conflictos preservando su ruta relativa a `$HOME`.
5. Se escribe `manifest.txt`, se genera `manifest.sha256` y se verifica con
   `sha256sum -c`.
6. Se actualiza `LATEST` y luego se ejecuta Stow.

No se usa `stow --adopt`. Si un destino llega al repositorio a través de un
directorio enlazado, el script avisa y no lo sobrescribe.

El instalador integral `./install` usa estas mismas garantías: primero ejecuta
`deploy-dotfiles.sh --backup-only`, luego prepara directorios locales y al final
despliega con Stow. En `--dry-run` no crea backups ni enlaces.

## Qué queda fuera de Stow

No se versionan ni enlazan:

- Configuración y archivos generados del entorno gráfico local (Niri, greetd,
  temas y estado asociado).
- El tema activo `~/.config/ghostty/themes/dankcolors` y el archivo local
  `~/.config/ghostty/config` cuando existe. El respaldo versionado
  `assets/ghostty/dankcolors` no se enlaza con Stow: `deploy-dotfiles.sh` lo
  copia como archivo regular sólo si falta el tema activo y nunca lo
  sobrescribe.
- `~/.config/opencode/service.json`, `auth.json`, sesiones, logs y caché. Los
  cuatro archivos versionados de `.config/opencode/` sí se enlazan de forma
  individual; `~/.config/opencode/` sigue siendo un directorio real.
- `~/.config/zsh/local.zsh`, `~/.gitconfig.local`, `~/.bashrc.local`.
- `~/.opencode/`, `~/.config/gh/`, `~/.hermes/` y `~/Documents/AI-RAG/`.

Clasificación dentro de `.config`:

- **Canónico:** `bash/`, `ghostty/config.ghostty`, `opencode/`, `starship.toml`,
  `zsh/` y `git/delta.gitconfig` cuando `delta` está instalado.
- **Opcional:** `hypr/bindings.lua` sólo con `--with-hypr`.
- **Auxiliar:** `ghostty/personal.conf` para un archivo local de Ghostty; no es
  importado por `config.ghostty`.
- **Legado no desplegado:** `~/dotfiles/opencode/.config/opencode/`.

## Simulación y verificación

`stow -n` muestra `LINK:`/`MKDIR:` sin modificar el sistema y falla ante
conflictos con archivos reales. Después de aplicar:

```bash
./scripts/verify.sh --repo
./scripts/verify.sh
```

Comprobaciones manuales útiles:

```bash
find "$HOME/.config/zsh" -type l -printf '%p -> %l\n'
find "$HOME/.config/ghostty" -maxdepth 2 -printf '%y %p -> %l\n'
find "$HOME/.config/opencode" -maxdepth 2 -printf '%y %p -> %l\n' | sort
for f in ~/.zshenv ~/.zprofile ~/.zshrc ~/.bashrc ~/.bash_profile ~/.gitconfig; do
  printf '%s -> %s\n' "$f" "$(readlink -f "$f")"
done
```

En `~/.config/opencode/` deben verse enlaces individuales para `AGENTS.md`,
`opencode.jsonc`, `dcp.jsonc` y `examples/opencode.omniroute.jsonc`. El archivo
local `service.json` debe seguir siendo un archivo regular ajeno a Stow; no se
lee, no se sigue con `readlink -f` y no se modifica durante la verificación.

Ghostty y Zsh:

```bash
ghostty +validate-config
ghostty +show-config --no-pager
zsh -lic 'HISTFILE=/dev/null; echo ok'
zsh -lc 'HISTFILE=/dev/null; echo ok'
```

## Reglas de seguridad

- Nunca usar `stow --adopt`.
- No ejecutar `git add .`, commits ni push como parte del despliegue.
- Simular siempre antes de aplicar y revisar que la salida no proponga cambios
  sobre configuraciones ajenas al alcance.
- Si existe un archivo real o enlace ajeno en el destino, detenerse y
  respaldarlo primero.
- Mantener backups anteriores; crear uno nuevo antes de cambios.
- No tocar configuraciones generadas ni archivos runtime de OpenCode.
- Si una operación requiere contraseña, detenerse y pedir al usuario que la
  ejecute.

## Retirar enlaces

Sólo se retiran los enlaces gestionados; los archivos del repositorio
permanecen:

```bash
cd ~/dotfiles
stow -D -v home
stow -D -v --ignore='^hypr($|/)' --ignore='^git/delta\.gitconfig$' \
  -t "$HOME/.config" .config
```

`stow -D` sobre `.config` retira los enlaces gestionados de Zsh, Ghostty,
OpenCode y demás módulos. Los archivos locales no gestionados, como
`~/.config/opencode/service.json`, permanecen en el sistema.

## Backups y rollback

| Backup | Uso |
|---|---|
| `20261228-154007` | estado previo a la primera fase; intacto |
| `20261228-160452` | estado completo previo a Fase 3; 327 archivos con SHA-256 verificado |
| `20261230-071537-task06-docs` | documentos previos a la auditoría Tarea 06; manifiesto verificado |
| `20261230-074646-task05-alineacion` | árbol de trabajo, archivos locales de `$HOME` y metadatos previos a la Tarea 05; manifiesto verificado |
| `20261230-080316` | `.bashrc`, `.bash_profile` y `.gitconfig` locales movidos durante el despliegue real; manifiesto SHA-256 verificado |
| `20261230-090152-task05c-files` | archivos editados al inicio de la Tarea 05C; manifiesto SHA-256 verificado |
| `20261230-092452-task05c-pre-filter-worktree` | archivos de trabajo (sin `.git` ni historia) previos al saneamiento Git; manifiesto SHA-256 verificado |
| `20261231-221159-task-master-audit` | scripts y documentación previos a la auditoría del 2026-12-31; manifiesto SHA-256 verificado |
| `20261231-221342-task-master-gitconfig` | `home/.gitconfig` y `scripts/test.sh` previos a retirar la identidad Git del repositorio; manifiesto SHA-256 verificado |
| `20261231-233511-task-ghostty-portability` | scripts, configuración de Ghostty y documentación previos al respaldo versionado del tema; manifiesto SHA-256 verificado |
| `20261231-234215-task-eof-whitespace` | `home/.bash_profile`, `home/.bashrc` y `home/.zshrc` antes de quitar líneas vacías finales; manifiesto SHA-256 verificado |

`~/.dotfiles-backup/LATEST` apunta a `20261230-080316`, el último backup
verificado del despliegue. Los backups posteriores de archivos y metadatos no
reemplazan esa referencia; el snapshot previo al saneamiento Git no contiene
historia ni objetos del repositorio.

Para rollback de un archivo concreto, restaurar desde el backup correspondiente
sin sobrescribir cambios concurrentes. Para retirar el despliegue actual:

```bash
cd ~/dotfiles
stow -D -v home
stow -D -v --ignore='^hypr($|/)' --ignore='^git/delta\.gitconfig$' \
  -t "$HOME/.config" .config
```

Luego restaurar manualmente desde `~/.dotfiles-backup/<timestamp>/` lo que se
necesite.
