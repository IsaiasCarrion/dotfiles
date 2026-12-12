# GNU Stow: estado, despliegue y vuelta atrás

Cada carpeta de primer nivel es un paquete Stow que reproduce su ruta bajo
`$HOME`. `.stowrc` contiene `--no-folding`, así que Stow enlaza **archivos
individuales** y no directorios completos (si enlazara `~/.config/git` entero,
todo lo que escriba Git terminaría dentro del repo).

## Estado actual (Omarchy 4.6.1)

GNU Stow 2.4.1 está instalado. Los paquetes desplegados son:

| Paquete | Destino | Estado |
|---|---|---|
| `bash` | `~/.bashrc`, `~/.bash_profile` | desplegado |
| `bash-arch` | `~/.config/bash/pacman.sh` | desplegado |
| `git` | `~/.gitconfig`, `~/.gitignore_global` | desplegado |
| `opencode` | `~/.config/opencode/opencode.jsonc`, `AGENTS.md`, `dcp.jsonc`, plantilla | desplegado |
| `hypr` | `~/.config/hypr/bindings.lua` | desplegado |
| `zsh` | `~/.zshenv`, `~/.zprofile`, `~/.zshrc`, `~/.config/zsh/` | desplegado si se autorizó; nunca cambia la shell de login |
| `git-delta` | `~/.config/git/delta.gitconfig` | no desplegado: falta el binario `delta` |

`hypr` solo aporta el archivo de overrides personales. No contiene
`hyprland.lua`, `input.lua`, `looknfeel.lua`, `monitors.lua` ni los defaults de
Omarchy. Ghostty, Starship y el escritorio siguen siendo de Omarchy.

## Simular antes de aplicar

```bash
cd ~/dotfiles

# Simulación sin escribir nada
stow -n -v -t "$HOME" bash bash-arch git opencode hypr zsh

# Incluir delta solo si está instalado
command -v delta && stow -n -v -t "$HOME" git-delta
```

`stow -n` muestra `LINK:` para lo que crearía y falla si hay un archivo real en
el destino. No crea enlaces ni mueve archivos.

## Despliegue real

El script recomendado respalda conflictos antes de enlazar:

```bash
./scripts/deploy-dotfiles.sh --dry-run   # conflictos + simulación
./scripts/deploy-dotfiles.sh             # aplicar con confirmación
```

o manualmente, después de resolver conflictos:

```bash
cd ~/dotfiles
stow -v -t "$HOME" bash bash-arch git opencode hypr zsh
command -v delta && stow -v -t "$HOME" git-delta
```

Reglas:

- **Nunca** `stow --adopt`: adoptar sobrescribe el repo con lo que haya en
  `$HOME`.
- Si un archivo real existe en el destino, `deploy-dotfiles.sh` lo mueve a
  `~/.dotfiles-backup/<timestamp>/` con un `manifest.txt`; no lo borra.
- Si un enlace apunta a otro sitio, también se respalda; no se pisa.
- `--dry-run` no crea respaldos ni enlaces.

## Rehacer enlaces tras agregar/renombrar archivos

```bash
stow -R -v -t "$HOME" hypr
stow -R -v -t "$HOME" zsh
```

`-R` vuelve a enlazar ese paquete. No usar `-R` sobre un paquete que tenga
archivos locales sin respaldar.

## Retirar un paquete

```bash
stow -D -v -t "$HOME" hypr
stow -D -v -t "$HOME" zsh   # solo si no vas a usar Zsh
```

Borra solo los enlaces; los archivos del repo quedan intactos. No ejecutar `-D`
sobre `bash` sin haber leído la sección de vuelta atrás.

## Verificar

```bash
./scripts/verify.sh          # despliegue real + entorno Omarchy
./scripts/verify.sh --repo   # solo el repositorio, sin links en HOME
./scripts/test.sh            # pruebas completas en HOMEs temporales
```

`verify.sh` consulta el plugin de OpenCode; si no querés tocar su caché, usá
las comprobaciones manuales de `docs/inventory.md` o `test.sh`.

## Vuelta atrás

Primero se retiran los enlaces gestionados. Después se restauran únicamente los
pares reales del manifiesto: líneas con formato `origen -> respaldo` cuyo
respaldo esté **dentro** del directorio de backup. Se ignoran encabezados,
comentarios y líneas informativas como `enlace: ...`.

```bash
cd ~/dotfiles
stow -D -v -t "$HOME" bash bash-arch git opencode hypr
command -v delta && stow -D -v -t "$HOME" git-delta

for backup in "$HOME"/.dotfiles-backup/*/; do
    backup="${backup%/}"
    [ -L "$backup" ] && continue
    [ -f "$backup/manifest.txt" ] || continue
    while IFS= read -r line; do
        [[ "$line" == *" -> "* ]] || continue
        orig="${line%% -> *}"
        dest="${line#* -> }"

        # Solo pares de restauración reales: el respaldo debe estar dentro del backup.
        case "$dest" in
            "$backup"/*) ;;
            *) continue ;;
        esac
        case "$orig" in
            "$HOME"/*) ;;
            *) continue ;;
        esac

        [[ -e "$dest" || -L "$dest" ]] || {
            printf 'falta el respaldo: %s\n' "$dest" >&2
            continue
        }
        if [[ -e "$orig" || -L "$orig" ]]; then
            printf 'ya existe, no se pisa: %s\n' "$orig" >&2
            continue
        fi

        mkdir -p -- "$(dirname -- "$orig")"
        cp -a -- "$dest" "$orig"
    done <"$backup/manifest.txt"
done
```

`LATEST` apunta al backup más reciente y sirve para inspeccionarlo, pero no es
una restauración completa: los originales de Bash y de Hyprland están en
backups distintos. El bucle recorre todos los backups y restaura cada par una
sola vez; si el destino ya existe, no lo pisa.

## Backups existentes

| Backup | Contenido |
|---|---|
| `20261114-074343-bash` | `.bashrc`, `.bash_profile`, `original-files/` y manifiesto |
| `20261114-074832-global` | solo manifiesto; no hubo conflictos globales |
| `20261115-080708` | `bindings.lua` original y manifiesto (creado al desplegar `hypr`) |

Los backups viven fuera del repositorio y no se versionan. No se eliminan
automáticamente.
