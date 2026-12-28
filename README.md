# dotfiles — Omarchy + Hyprland + Ghostty + Zed + OpenCode + Zsh

Configuración personal para **Omarchy 4.6.1** (Arch Linux + Hyprland),
**Arch Linux** y **CachyOS**, administrada con
[GNU Stow](https://www.gnu.org/software/stow/). Cada carpeta de primer nivel es
un **paquete** que reproduce su ruta bajo `$HOME`; Stow crea los enlaces
simbólicos. No hay framework ni instalador opaco: Bash, Zsh, pacman y Stow.

Omarchy ya administra el escritorio, Hyprland, los temas, Bash, Starship, Git
base y la configuración base de Ghostty/OpenCode. Este repositorio **no duplica**
esas capas: solo agrega preferencias personales, un paquete Zsh autónomo y las
herramientas que no vienen en la imagen. En **Arch Linux o CachyOS sin Omarchy**
los paquetes comunes funcionan igual y el paquete `hypr` (específico de Omarchy)
se omite automáticamente. Detalle y diferencias:
[docs/portabilidad.md](docs/portabilidad.md).

> **Regla de oro:** Stow se ejecuta desde la raíz del repositorio. `bootstrap.sh`
> resuelve esa ruta solo, así que podés invocarlo desde cualquier directorio.

## Inicio rápido

```bash
git clone https://github.com/IsaiasCarrion/dotfiles.git ~/dotfiles
cd ~/dotfiles

./scripts/test.sh          # pruebas seguras, no toca tu HOME
./bootstrap.sh --dry-run   # muestra todo sin cambiar nada
./bootstrap.sh             # instala lo que falta, despliega y verifica
gh auth login              # única autenticación manual necesaria
```

El bootstrap **no** cambia la shell: Omarchy ya usa Bash. También despliega el
paquete `zsh` sin activarlo. No toca Ghostty, Starship ni el escritorio.

### Requisitos

- Omarchy, Arch Linux, CachyOS o una distribución Arch compatible
  (`/etc/os-release` con `ID=omarchy`, `ID=cachyos` o `ID_LIKE=arch`).
- `sudo` para instalar paquetes.
- Conexión a Internet para los repositorios oficiales.
- No se requiere AUR para la instalación normal. El único módulo AUR es NetBird,
  que es opcional y detecta `paru`/`yay` sin instalarlos.

## Estructura

```
dotfiles/
├── bootstrap.sh                     # entrada: ./bootstrap.sh [opciones]
├── scripts/
│   ├── lib.sh                       # helpers (dry-run, sudo, backups, manifiestos)
│   ├── bootstrap.sh                 # orquestador: paquetes → Stow → verificación
│   ├── install-packages.sh          # pacman, solo lo ausente
│   ├── deploy-dotfiles.sh           # Stow con respaldo de conflictos
│   ├── verify.sh                    # repo (--repo) o despliegue + Omarchy
│   ├── test.sh                      # pruebas en HOMEs temporales
│   ├── diagnose-system.sh           # diagnóstico de solo lectura
│   ├── ghostty-personal.sh          # preferencias Ghostty sin tocar el tema
│   ├── install-netbird.sh           # opcional: NetBird (AUR)
│   ├── install-addy-skills.sh       # opcional, commit fijado
│   └── install-graphify.sh          # opcional, versión fijada
├── packages/
│   ├── base.txt                     # stow y utilidades del bootstrap
│   ├── common.txt                   # CLI usado por las configuraciones
│   ├── apps.txt                     # Ghostty, OpenCode, Obsidian
│   └── optional.txt                 # Zed, Go, Rust, Podman, OBS (--with-optional)
├── bash/.bashrc                     # -> ~/.bashrc (carga el rc de Omarchy)
├── bash/.bash_profile               # -> ~/.bash_profile
├── bash-arch/.config/bash/pacman.sh # -> ~/.config/bash/pacman.sh
├── zsh/.zshenv                      # -> ~/.zshenv (entorno no interactivo)
├── zsh/.zprofile                    # -> ~/.zprofile (login)
├── zsh/.zshrc                       # -> ~/.zshrc (interactivo, modular)
├── zsh/.config/zsh/                 # -> ~/.config/zsh (módulos, aliases, funciones)
├── git/.gitconfig                   # -> ~/.gitconfig (complemento de Omarchy)
├── git/.gitignore_global            # -> ~/.gitignore_global
├── git-delta/.config/git/delta.gitconfig  # opcional, solo si delta existe
├── hypr/.config/hypr/bindings.lua   # -> ~/.config/hypr/bindings.lua (solo overrides)
├── opencode/.config/opencode/
│   ├── opencode.jsonc               # configuración global V2 (se fusiona)
│   ├── AGENTS.md                    # Ponytail Lite + reglas de tokens/seguridad
│   ├── dcp.jsonc                    # DCP fijado y sin auto-update
│   └── opencode.omniroute.example.jsonc
├── assets/ghostty/personal.conf     # fragmento no visual (no se stowea)
├── docs/
│   ├── omarchy.md                   # qué administra Omarchy
│   ├── ghostty.md                   # cómo se preserva el tema
│   ├── stow.md                      # despliegue por paquete
│   ├── inventory.md                 # paquetes, plugins y estado local
│   ├── opencode.md                  # configuración V2 y convivencia
│   ├── applications.md              # Zed, Obsidian y apps opcionales
│   ├── post-install.md              # post-instalación y módulos opcionales
│   ├── portabilidad.md              # Arch/CachyOS/Omarchy, dependencias y límites
│   └── reinstall.md                 # recuperar el entorno desde cero
├── AUDIT.md                         # auditoría y decisiones
├── .stowrc                          # --no-folding + --target=$HOME
└── .gitignore                       # secretos, respaldos y archivos locales
```

## Paquetes Stow

| Paquete | Qué aporta | Alcance | Requiere |
|---|---|---|---|
| `bash` | `.bashrc` que carga Omarchy (si existe) + preferencias/funciones propias | Arch/CachyOS/Omarchy | bash |
| `bash-arch` | `pkgs`, `pkgrm`, `pacup`, `pkgclean` para pacman | Arch/CachyOS/Omarchy | pacman, fzf (opcional) |
| `git` | Complementos de Git y `.gitignore_global` | Portable | git (`gh` opcional) |
| `git-delta` | delta como pager de Git | Opcional | `delta` (paquete `git-delta`) |
| `opencode` | Configuración global V2, DCP y reglas | Arch/CachyOS/Omarchy | opencode |
| `hypr` | Solo `bindings.lua`: overrides personales de teclas | **Solo Omarchy** (`--with-omarchy` para forzarlo) | Hyprland con config Lua de Omarchy |
| `zsh` | `.zshenv`, `.zprofile`, `.zshrc` y módulos en `~/.config/zsh` | Portable | zsh (opcional: starship, zoxide, fzf, mise, bat) |

No hay paquetes Stow de **Ghostty**, **Starship** ni del escritorio:

- **Ghostty** y su tema son de Omarchy. Ver [docs/ghostty.md](docs/ghostty.md).
- **Starship** ya lo instala, configura e inicializa Omarchy.
- El **escritorio** (Hyprland, Omarchy shell, `hyprland.lua`, `input.lua`,
  `looknfeel.lua`, `monitors.lua`) nunca se stowea. `hypr` solo aporta el
  archivo de overrides que Omarchy carga después de sus defaults.

## Bootstrap

```bash
./bootstrap.sh [opciones]
```

| Opción | Efecto |
|---|---|
| `--dry-run` | Muestra comandos y conflictos; no modifica nada |
| `--yes`, `-y` | No pregunta antes de mover archivos |
| `--with-optional` | Instala `packages/optional.txt` (Zed, Go, Rust, Podman, OBS) |
| `--with-omarchy` | Despliega `hypr` aunque el sistema no sea Omarchy |
| `--no-packages` | No toca pacman |
| `--no-apps` | No instala `packages/apps.txt` (Ghostty, OpenCode, Obsidian) |
| `--no-deploy` | No ejecuta Stow |
| `--no-verify` | No ejecuta las verificaciones finales |
| `--help` | Ayuda |

Pasos:

1. Verifica que sea Omarchy/Arch y que exista pacman.
2. Instala solo los paquetes ausentes de `base.txt`, `common.txt` y `apps.txt`.
3. Despliega los paquetes Stow, moviendo conflictos a `~/.dotfiles-backup/<timestamp>/`.
4. Verifica enlaces, sintaxis, JSONC, aplicaciones, tema de Omarchy y secretos.

Los pasos también se pueden ejecutar sueltos:

```bash
./scripts/install-packages.sh --dry-run
./scripts/install-packages.sh --with-optional
./scripts/deploy-dotfiles.sh --dry-run
./scripts/verify.sh --repo
./scripts/verify.sh
./scripts/diagnose-system.sh
```

### Qué instala

- **Base** (`packages/base.txt`): `stow`, `curl`, `jq`, `7zip`, `unzip`, `zsh`.
  El resto del sistema base lo provee la distribución.
- **CLI** (`packages/common.txt`): `bash-completion`, `ripgrep`, `fzf`, `fd`,
  `bat`, `eza`, `zoxide`, `starship`, `tmux`, `neovim`, `tree`, `python`,
  `git-delta`, `github-cli`, `uv`. El instalador omite lo que ya esté presente.
- **Aplicaciones** (`packages/apps.txt`): `ghostty`, `opencode`, `obsidian`.
- **Opcionales** (`packages/optional.txt`): `zed`, `go`, `rust`, `podman`,
  `obs-studio`. Zed no es una dependencia de ninguna configuración desplegada:
  si falta, `verify.sh` lo informa pero no falla.

Si una versión de Omarchy provee `gh`, `opencode` o `uv` mediante mise, el
instalador lo detecta y omite el paquete pacman para no duplicarlo; en Arch
puro o CachyOS los instala desde los repositorios oficiales. Los paquetes
exclusivos de CachyOS no se usan.

No se instala nada del escritorio. Docker ya viene con Omarchy; el repo no lo
reinstala ni lo habilita. Podman queda como opción.

### Qué protege

- **Nunca usa `stow --adopt`.**
- Si `~/.bashrc`, `~/.bash_profile`, `~/.gitconfig` o `~/.config/opencode/*.jsonc`
  ya existen como archivos reales, los **mueve** a
  `~/.dotfiles-backup/<timestamp>/` (con `manifest.txt`) antes de enlazar.
- Si un enlace apunta a otro sitio, lo trata como conflicto y lo respalda; no lo pisa.
- `--dry-run` jamás crea respaldos, instala paquetes ni escribe enlaces.
- No stowea ni edita archivos administrados por Omarchy (Ghostty, Starship,
  Hyprland, temas, escritorio).

## Shell: Bash + Omarchy

`bash/.bashrc` no reimplementa Omarchy. Carga, en orden:

1. `/usr/share/omarchy/default/bash/env-bootstrap` (`OMARCHY_PATH`, mise, PATH).
2. `/usr/share/omarchy/default/bash/rc` (aliases, funciones, mise, Starship,
   zoxide, fzf, completados).
3. Preferencias personales: PATH de Cargo/Go, historial extendido, funciones de
   venv/uv, `extract`, `mkpaths`, `gpush`, alias de seguridad y pacman.

No hay una segunda inicialización de Starship, zoxide ni fzf, y no se pisan
`EDITOR`, `BROWSER` ni `MANPAGER` (los define Omarchy). `bash/.bash_profile`
solo carga `~/.bashrc` una vez.

La shell de login la administra Omarchy (Bash). No hay `chsh` ni script de
cambio de shell. `bash` sigue siendo el respaldo funcional del repositorio.

### Zsh modular (sin Omarchy)

El paquete `zsh` es independiente: no sourcea ningún archivo de Omarchy y
funciona en Arch limpio o derivados.

- `.zshenv`: solo entorno (XDG, `PATH` idempotente con `typeset -U path`,
  `EDITOR`, `PAGER`, locale). No ejecuta `compinit`, prompt ni plugins.
- `.zprofile`: únicamente `umask 022`.
- `.zshrc`: carga módulos de `~/.config/zsh/config`, aliases por tema,
  funciones autoload, integraciones opcionales y `local.zsh`.
- `~/.config/zsh/config/`: `options`, `history`, `completion`, `keybindings`,
  `prompt`. `compinit` corre exactamente una vez por shell interactivo.
- `~/.config/zsh/functions/`: `v`, `mkvenv`, `extract`, `mkpaths`, `gpush` y los
  envoltorios `uv*`, portados a sintaxis Zsh nativa.
- `~/.config/zsh/integrations/tools.zsh`: Starship, zoxide, fzf, mise y bat solo
  si los binarios existen. `ZSH_NO_INTEGRATIONS=1` desactiva el archivo entero.
- `~/.config/zsh/local.zsh`: overrides privados, fuera de Git.

Instalación y prueba aislada, sin tocar el `$HOME` real:

```bash
cd ~/dotfiles
tmp="$(mktemp -d)"
HOME="$tmp" stow -v -t "$tmp" zsh
HOME="$tmp" zsh -lic 'exit'
HOME="$tmp" zsh -ic 'exit'
HOME="$tmp" stow -D -v -t "$tmp" zsh
find "$tmp" -type l -print      # no debe quedar ningún enlace del paquete
rm -rf "$tmp"
```

Despliegue real (no cambia la shell de login):

```bash
cd ~/dotfiles
stow -v -t "$HOME" zsh
exec zsh                        # probar sin chsh
```

Para usarlo como shell de login, primero validá una semana con `exec zsh`; luego
`chsh -s /usr/bin/zsh` (paso manual, nunca automatizado). Ghostty sigue lanzando
Bash hasta que cambies su `command` a mano.

## Git + Omarchy

Omarchy entrega `~/.config/git/config` con la identidad, los aliases base y los
ajustes generales. El paquete `git` de este repo enlaza `~/.gitconfig`, que Git
lee **después** y por eso solo contiene complementos:

- `init.defaultBranch=main`, `fetch.prune`, `rebase.autoStash`,
  `merge.conflictstyle=zdiff3` y aliases personales.
- `core.excludesfile = ~/.gitignore_global`.
- El helper portable `!gh auth git-credential` para GitHub, que evita depender
  de la ruta versionada de mise que usa Omarchy.
- Includes opcionales de `~/.config/git/delta.gitconfig` (`delta`) y
  `~/.gitconfig.local` (identidad y ajustes del equipo).
- **Nunca** fija `user.name`, `user.email` ni claves de firma.

La identidad se configura en la base de Omarchy o, si falta, en
`~/.gitconfig.local`:

```bash
git config --file ~/.gitconfig.local user.name  "Tu Nombre"
git config --file ~/.gitconfig.local user.email "tu@correo"
```

Verificación:

```bash
git config --list --show-origin | grep -E 'user\.|credential|include'
git config --get user.email
gh auth status
```

`git-delta` es opcional: si `delta` no existe, su paquete Stow no se despliega y
el include se ignora sin error. No se modifica la autenticación de Git ni de
`gh`; la única acción manual es `gh auth login`.

## Ghostty: tema de Omarchy intacto

Regla obligatoria: Ghostty conserva **exactamente** el tema de Omarchy.

- Omarchy entrega `~/.config/ghostty/config` con
  `config-file = ?"~/.local/state/omarchy/current/theme/ghostty.conf"`.
- El repo no versiona colores, paletas ni `theme =`.
- No hay paquete Stow `ghostty/`.
- `scripts/ghostty-personal.sh` es opcional y solo agrega preferencias no
  visuales (tamaño de fuente, scrollback, atajos), con respaldo y validación.

```bash
./scripts/ghostty-personal.sh --dry-run
./scripts/ghostty-personal.sh
```

Detalle: [docs/ghostty.md](docs/ghostty.md).

## Stow: uso manual

Primero simulá y después aplicá. En este equipo los paquetes `bash`,
`bash-arch`, `git`, `opencode`, `zsh` y `hypr` están desplegados; `git-delta`
queda fuera porque `delta` no está instalado. La simulación debe salir limpia
cuando todo está al día:

```bash
cd ~/dotfiles
# Arch/CachyOS/Omarchy (común)
stow -n -v bash bash-arch git opencode zsh
stow -v    bash bash-arch git opencode zsh

# Solo en Omarchy (o con --with-omarchy si usás su config de Hyprland)
stow -n -v hypr
stow -v    hypr

# Opcional, solo si delta está instalado
command -v delta && stow -v git-delta
```

`.stowrc` fija `--no-folding` y `--target=$HOME`, por lo que `stow` puede
ejecutarse desde cualquier ubicación del repositorio sin escribir en el
directorio padre del clon.

Rehacer enlaces después de agregar o renombrar archivos dentro de un paquete:

```bash
stow -R -v hypr
```

Retirar un paquete (borra solo los enlaces, nunca los archivos del repo):

```bash
stow -D -v git-delta
```

Verificar:

```bash
ls -l ~/.bashrc ~/.bash_profile ~/.gitconfig ~/.config/hypr/bindings.lua
./scripts/verify.sh           # despliegue real
./scripts/verify.sh --repo    # solo el repositorio
```

### Reglas de Stow

1. Un paquete = una responsabilidad. No crees paquetes vacíos.
2. La ruta dentro del paquete es la ruta bajo `$HOME`.
3. No agregues archivos de Omarchy, secretos ni rutas privadas.
4. Agregá la fila en la tabla y la línea en la estructura de este README.
5. `.stowrc` usa `--no-folding`: enlaza archivos sueltos, no directorios enteros.
   Sin esa opción, `~/.config/git` sería un enlace al repo y todo lo que escriba
   Git terminaría versionado.
6. `--target=$HOME` evita depender de que el repositorio esté en `~/dotfiles`.

Guía completa: [docs/stow.md](docs/stow.md).

## OpenCode V2

La configuración global versionada vive en `opencode/.config/opencode/`:

- `opencode.jsonc`: modelo, plugins, límites de salida y compactación, permisos.
- `AGENTS.md`: reglas globales (Ponytail Lite, disciplina de tokens, seguridad).
- `dcp.jsonc`: Dynamic Context Pruning fijado, sin auto-update.
- `opencode.omniroute.example.jsonc`: plantilla para OmniRoute, inactiva por defecto.

Omarchy entrega `~/.config/opencode/opencode.json` (solo `update: disable`) y
`cli.json` (tema de la TUI). OpenCode carga `config.json` → `opencode.json` →
`opencode.jsonc`, así que el archivo del repo se **fusiona encima** sin
reemplazar la base de Omarchy.

Decisiones importantes:

- **Ponytail** (`opencode-ponytail@4.7.3`) es un plugin de V1 y **no** corre en
  OpenCode V2. Sus reglas **Lite** viven en `AGENTS.md`.
- **DCP** (`@tarquinen/opencode-dcp@3.2.0`) soporta la API V2 y queda fijado.
- **OmniRoute** es opcional: se activa copiando su bloque a `opencode.jsonc` y
  definiendo `OMNIROUTE_API_KEY` en el entorno. Nunca se versiona la clave.
- **Addy skills** y **Graphify** son opcionales y no se cargan por defecto.

```bash
opencode --version
opencode plugin list
```

Detalles: [docs/opencode.md](docs/opencode.md).

## Aplicaciones

| Aplicación | Integración | Instalación | Actualización |
|---|---|---|---|
| Ghostty | Omarchy (tema/config) | `apps.txt` solo si falta | `omarchy update` |
| Zed | Editor (opcional) | `optional.txt` (`--with-optional`) | `omarchy update` |
| OpenCode | Agente/CLI | `apps.txt` (pacman o mise) | `omarchy update` |
| Obsidian | Notas | `apps.txt` solo si falta | `omarchy update` |
| Podman | Opcional | `--with-optional` | `omarchy update` |
| NetBird | Opcional (AUR) | `scripts/install-netbird.sh` | `install-netbird.sh --update` |
| OBS Studio | Opcional | `--with-optional` | `omarchy update` |

Detalle: [docs/applications.md](docs/applications.md).

## Escritorio (Omarchy / Hyprland)

Omarchy administra el escritorio. **No lo instales ni lo stowees desde acá.**
El repositorio no toca el shell de Omarchy, los temas ni los terminales. Ver
[docs/omarchy.md](docs/omarchy.md).

### Keybindings personales

El único archivo de Hyprland que administra este repo es
`hypr/.config/hypr/bindings.lua`, cargado por Omarchy después de sus defaults:

| Atajo | Acción |
|---|---|
| `Super + F` | Full width: maximiza en el workspace y conserva barra/escritorio |
| `Super + Alt + F` | Fullscreen real de Hyprland |

Se implementan con `o.rebind` (no `hl.bind`) para reemplazar el binding base y
evitar duplicados. Después de editar:

```bash
stow -R -v -t "$HOME" hypr
hyprctl reload
hyprctl configerrors
```

El resto de la configuración de Hyprland sigue en Omarchy.

## Actualizaciones

```bash
cd ~/dotfiles
git pull --ff-only
./bootstrap.sh            # idempotente: solo completa lo que falte
./scripts/verify.sh

omarchy update
```

- Después de cambiar archivos de un paquete: `stow -R -v <paquete>`.
- DCP está fijado a propósito. Para actualizarlo, cambiá la versión en
  `opencode.jsonc`, revisá las notas del plugin y volvé a ejecutar
  `opencode plugin list`.
- Addy skills está fijado a un commit. Actualizá `ADDY_COMMIT` solo después de
  revisar los cambios upstream.
- No se actualiza nada automáticamente ni se reinicia el sistema.

## Configuración local (no versionada)

| Archivo | Para qué |
|---|---|
| `~/.gitconfig.local` | Nombre, correo, clave de firma y ajustes del equipo |
| `~/.bashrc.local` | Aliases con IPs, variables privadas, excepciones por máquina |
| `~/.config/zsh/local.zsh` | Overrides privados de Zsh; ignorado por Git |
| `~/.ssh/config` | Accesos SSH |
| `~/.config/opencode/service.json` | Secreto generado por OpenCode; **nunca** se versiona |

Identidad de Git en un equipo nuevo (si Omarchy no la configuró):

```bash
git config --file ~/.gitconfig.local user.name  "Tu Nombre"
git config --file ~/.gitconfig.local user.email "tu@correo"
```

## Respaldos y vuelta atrás

Cada despliegue con conflictos crea un directorio con el archivo original y un
`manifest.txt`. Los backups actuales son:

```
~/.dotfiles-backup/
├── 20261114-074343-bash/    # ~/.bashrc, ~/.bash_profile, original-files/
├── 20261114-074832-global/  # solo manifiesto; no hubo conflictos
├── 20261115-080708/         # bindings.lua original (paquete hypr)
└── LATEST -> backup más reciente
```

`LATEST` apunta al backup más reciente, pero no contiene todos los originales.
Para una vuelta atrás completa hay que recorrer todos los backups.

Volver atrás:

```bash
cd ~/dotfiles
stow -D -v -t "$HOME" bash bash-arch git opencode zsh hypr
command -v delta && stow -D -v -t "$HOME" git-delta

for backup in "$HOME"/.dotfiles-backup/*/; do
    backup="${backup%/}"
    [ -L "$backup" ] && continue
    [ -f "$backup/manifest.txt" ] || continue
    while IFS= read -r line; do
        [[ "$line" == *" -> "* ]] || continue
        orig="${line%% -> *}"
        dest="${line#* -> }"
        case "$dest" in "$backup"/*) ;; *) continue ;; esac
        case "$orig" in "$HOME"/*) ;; *) continue ;; esac
        [[ -e "$dest" || -L "$dest" ]] || continue
        [[ -e "$orig" || -L "$orig" ]] && continue
        mkdir -p -- "$(dirname -- "$orig")"
        cp -a -- "$dest" "$orig"
    done <"$backup/manifest.txt"
done
```

El filtro `case "$dest" in "$backup"/*)` es importante: ignora encabezados y
líneas informativas como `enlace: ...` que no son pares de restauración. El
procedimiento no borra archivos ajenos al manifiesto y no usa
`stow --adopt`. Los respaldos viven fuera del repositorio y están cubiertos por
`.gitignore`. Guía completa: [docs/stow.md](docs/stow.md).

## Seguridad

- No se versionan `service.json`, `auth.json`, `.env`, claves privadas ni
  `dcp-prompts/`.
- En `opencode.jsonc` usá `{env:VARIABLE}` o `{file:ruta}`; nunca escribas claves.
- `scripts/verify.sh` y `scripts/test.sh` buscan archivos sensibles y patrones
  obvios de secretos.
- No se descargan ni ejecutan instaladores remotos: todo sale de pacman (salvo
  Stow temporal para las pruebas y AUR para NetBird, ambos explícitos).
- No se agrega al usuario al grupo `docker` (equivale a root).
- No se aplica endurecimiento del sistema ni se modifican PAM, sysctl o repositorios.
- **Historial:** las claves SSH privadas de commits antiguos fueron retiradas
  con una reescritura previa (ver `AUDIT.md`). El escaneo del 2026-12-28
  detectó además una clave de API de OpenWeatherMap en un `weather.py` histórico
  (commit `3ec0fb0fbf`); fue revocada y retirada del historial reescrito y
  publicado el mismo día, reemplazándola por `REDACTED_OPENWEATHERMAP_API_KEY`.
  Los blobs de caché de VS Code que coinciden con el patrón `AKIA` son URLs
  prefirmadas de GitHub, no credenciales propias. `verify.sh` revisa secretos
  sin imprimir valores. Clones anteriores a la reescritura deben volver a
  clonarse o sincronizarse con la nueva historia.

Inventario de paquetes, plugins y estado local: [docs/inventory.md](docs/inventory.md).

## Problemas frecuentes

| Síntoma | Causa / solución |
|---|---|
| `existing target is neither a link nor a directory` | Archivo real en el destino. Usá `./scripts/deploy-dotfiles.sh` (respalda) o movelo a `.orig`. |
| `stow: command not found` | `sudo pacman -S stow`; el paso de paquetes lo instala. |
| `pacman failed` al instalar | Base de datos vieja: `omarchy update` y reintentar. |
| `starship`/`zoxide` no aparecen | Omarchy los inicializa desde su rc; verificá que `~/.bashrc` cargue `default/bash/rc`. |
| Ghostty cambió de tema | No stowees Ghostty. Revisá `~/.config/ghostty/config` y `./scripts/verify.sh`. |
| `ghostty +validate-config` falla | `ghostty-personal.sh` restaura el respaldo automáticamente; revisá el bloque personal. |
| `git diff` falla por `delta` | Desplegaste `git-delta` sin tener `delta`. `stow -D git-delta` o instalá `git-delta`. |
| `git` usa una ruta rara de `gh` | Omarchy apunta a una ruta de mise; el repo la reemplaza por `!gh auth git-credential`. |
| `opencode plugin list` no muestra DCP | El servicio aún no arrancó o falta red; reintentá tras el primer inicio. |
| `opencode.jsonc` no se aplica | Verificá el orden: `config.json` → `opencode.json` → `opencode.jsonc`. |
| `gh` pide autenticación | `gh auth login` (única acción manual esperada). |

## Validación

Las pruebas no tocan el `$HOME` real: despliegan en directorios temporales.

```bash
for f in bootstrap.sh scripts/*.sh bash/.bashrc bash/.bash_profile \
         bash-arch/.config/bash/pacman.sh; do bash -n "$f"; done
find zsh -type f -print0 | xargs -0 -n1 zsh -n

./scripts/test.sh          # sintaxis, JSONC, manifiestos, Stow, Bash+Zsh, idempotencia
./scripts/verify.sh --repo # integridad del repo, sin desplegar
./scripts/verify.sh        # solo después de desplegar
hyprctl reload && hyprctl configerrors
./scripts/diagnose-system.sh
```

`verify.sh` comprueba que Ghostty siga usando el tema dinámico de Omarchy y que
el repo no contenga colores ni un `theme =`. `test.sh` descarga GNU Stow a un
directorio temporal si no está instalado, para poder ejecutar
`stow --simulate` sin modificar el sistema. `verify.sh` consulta
`opencode plugin list`; si no querés tocar la caché de OpenCode, omitilo y usá
`test.sh` más las comprobaciones manuales de [docs/inventory.md](docs/inventory.md).
`diagnose-system.sh` distingue GPU detectada, driver instalado y driver activo.

`--dry-run` no instala nada y no escribe enlaces. Ver [AUDIT.md](AUDIT.md) para
el estado de las comprobaciones realizadas.
