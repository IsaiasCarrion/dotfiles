# Arquitectura operativa de dotfiles

Reglas obligatorias: [`../AGENTS.md`](../AGENTS.md). Entrada rápida:
[`../README.md`](../README.md). Estado verificado:
[inventory.md](inventory.md). Este documento es el mapa técnico vigente del
repositorio y del despliegue en `$HOME`.

## 1. Propósito y alcance

El repositorio mantiene configuraciones personales y portables para **Arch Linux**
(validadas en **CachyOS**) mediante GNU Stow:

- Bash, Zsh, Git, Starship, Zoxide, fzf, Ghostty y OpenCode.
- Integraciones condicionales: se activan solo si existe el binario o archivo
  correspondiente.
- Configuración opcional de Hyprland (`hypr/bindings.lua`) y de `delta`
  (`git/delta.gitconfig`).

Quedan fuera del repositorio:

- El entorno gráfico (Niri y componentes asociados), greetd y sus archivos
  generados.
- Temas locales generados fuera del repo, incluido el tema activo
  `~/.config/ghostty/themes/dankcolors`. El repositorio sólo guarda un respaldo
  en `assets/ghostty/dankcolors`.
- El estado runtime de aplicaciones (`service.json`, sesiones, caché, logs).
- La identidad privada de Git en `~/.gitconfig.local`, archivos privados de Zsh
  en `~/.config/zsh/local.zsh` y el shell de login del usuario.
- AI-RAG (`~/Documents/AI-RAG/`).

El punto de entrada integral es `./install`: simula con `--dry-run`, instala
faltantes con Pacman tras confirmación explícita y despliega con Stow. No usa
AUR ni `--noconfirm`; si Pacman falla, no continúa al despliegue. Los scripts
individuales siguen disponibles y `bootstrap.sh`/`deploy-dotfiles.sh` simulan
por defecto.

## 2. Árbol real del repositorio

```text
~/dotfiles/
├── .agents/
│   └── skills/
│       └── documentacion-tecnica-es/
│           └── SKILL.md          # reglas de redacción técnica en español
├── .config/                      # paquete Stow -> ~/.config
│   ├── bash/pacman.sh
│   ├── ghostty/
│   │   ├── config.ghostty
│   │   └── personal.conf
│   ├── git/delta.gitconfig
│   ├── hypr/bindings.lua
│   ├── opencode/
│   │   ├── AGENTS.md
│   │   ├── dcp.jsonc
│   │   ├── examples/opencode.omniroute.jsonc
│   │   └── opencode.jsonc
│   ├── starship.toml
│   └── zsh/
│       ├── aliases/
│       ├── config/
│       ├── functions/
│       ├── integrations/tools.zsh
│       └── local.zsh.example
├── .gitignore
├── .stowrc
├── AGENTS.md
├── README.md
├── assets/
│   └── ghostty/dankcolors        # respaldo del tema si falta el local
├── bootstrap.sh
├── install                       # instalador integral idempotente
├── docs/
│   ├── applications.md
│   ├── arch-linux.md
│   ├── architecture.md
│   ├── cachyos-niri.md
│   ├── ghostty.md
│   ├── inventory.md
│   ├── opencode.md
│   ├── portabilidad.md
│   ├── post-install.md
│   ├── reinstall.md
│   └── stow.md
├── home/                         # paquete Stow -> $HOME
│   ├── .bash_profile
│   ├── .bashrc
│   ├── .gitconfig
│   ├── .gitignore_global
│   ├── .zprofile
│   ├── .zshenv
│   └── .zshrc
├── opencode/                     # paquete legado; no se despliega ni modifica
├── packages/
│   ├── apps.txt
│   ├── base.txt
│   ├── common.txt
│   └── optional.txt
└── scripts/
    ├── bootstrap.sh
    ├── deploy-dotfiles.sh
    ├── diagnose-system.sh
    ├── ghostty-personal.sh
    ├── install-addy-skills.sh
    ├── install-graphify.sh
    ├── install-netbird.sh
    ├── install-packages.sh
    ├── lib.sh
    ├── test.sh
    └── verify.sh
```

## 3. Arquitectura de despliegue

### GNU Stow y dos targets

GNU Stow sólo administra paquetes de primer nivel dentro de su *stow dir*. Por
eso se usa un solo mecanismo con dos invocaciones:

| Paquete | Stow dir | Target | Resultado |
|---|---|---|---|
| `home` | `~/dotfiles` | `$HOME` (vía `.stowrc`) | `~/.bashrc`, `~/.zshrc`, `~/.gitconfig`, etc. |
| `.config` | `~/dotfiles` | `~/.config` explícito | `~/.config/{bash,ghostty,git,hypr,opencode,zsh}` y `starship.toml` |

`.stowrc` fija `--no-folding` y `--target=$HOME`. `--no-folding` crea enlaces
individuales por archivo y mantiene los directorios de `$HOME` como
directorios reales; por ejemplo, `~/.config/opencode/` sigue siendo un
directorio real que aloja `service.json` fuera del repositorio.

### Exclusiones y opciones

`scripts/deploy-dotfiles.sh` aplica estas reglas:

- **Por defecto simula.** No mueve archivos ni ejecuta Stow real hasta recibir
  `--apply`.
- `--yes` evita la confirmación interactiva al respaldar conflictos.
- `hypr/` se omite salvo `--with-hypr`.
- `git/delta.gitconfig` se omite si `delta` no está en `PATH`.
- Si falta `~/.config/ghostty/themes/dankcolors`, copia el respaldo
  `assets/ghostty/dankcolors` como archivo regular; si existe, no lo modifica.
- El paquete legado `opencode/` de la raíz nunca se despliega.
- `--no-folding` y `stow --adopt` quedan prohibidos como política operativa.

Los patrones de exclusión están anclados y validados con GNU Stow 2.4.1:

```text
--ignore=^hypr($|/)
--ignore=^git/delta\.gitconfig$
```

### Instalador integral `./install`

`./install` orquesta siete fases en una sola ejecución y es idempotente:

1. **Detección:** acepta Arch Linux y derivados (`ID` o `ID_LIKE=arch`) y exige
   `pacman`.
2. **Paquetes faltantes:** lee `packages/base.txt`, `common.txt` y `apps.txt`,
   consulta `pacman -Qq` y valida cada faltante con `pacman -Si`.
3. **Pacman:** explica que `pacman -Syu` actualiza el sistema completo y pide
   confirmación antes de ejecutarlo. Luego instala los faltantes con
   `sudo pacman -S --needed -- ...`, sin `--noconfirm` ni AUR. Si falla, se
   detiene y no despliega.
4. **Backup de conflictos:** ejecuta `deploy-dotfiles.sh --backup-only`, que
   crea `~/.dotfiles-backup/<timestamp>/` modo `700` con `manifest.sha256`
   verificado antes de mover conflictos.
5. **Configuraciones locales:** crea solo `~/.config`, `~/.local/share`,
   `~/.local/state` y `~/.cache`; informa si existe `service.json`,
   `local.zsh`, `.gitconfig.local`, `.bashrc.local` o el tema local, sin leerlos
   ni modificarlos.
6. **Stow:** ejecuta `deploy-dotfiles.sh --apply` (o `--dry-run`); `hypr` queda
   fuera salvo `--with-hypr`, `git/delta.gitconfig` se omite si falta `delta` y
   el tema de respaldo de Ghostty se copia sólo si falta el archivo local.
7. **Validación:** ejecuta `scripts/verify.sh` en aplicación real o
   `scripts/verify.sh --repo` en simulación.

Modos: `./install`, `./install --dry-run`, `./install --with-hypr` y
`./install --help`. En `--dry-run` no se invoca Pacman, no se crean backups ni
enlaces y no se crean directorios en `$HOME`.

#### Fases de recuperación

- **Fallo de Pacman:** corregir la causa (por ejemplo, base de datos
  desactualizada), reintentar `./install`; los paquetes ya instalados se omiten.
- **Conflicto en `$HOME`:** el archivo original queda en el backup con
  `manifest.txt` y `manifest.sha256`; restaurarlo desde allí si se cancela o se
  requiere rollback.
- **Fallo de Stow o de verificación:** corregir el problema y repetir
  `./install`; no borrar backups ni usar `stow --adopt`.
- **Rollback de enlaces:** `stow -D` para `home` y `.config` y restaurar solo
  los archivos necesarios desde el backup correspondiente.

### Conflictos y backups

Antes de crear enlaces, el script detecta archivos reales o enlaces ajenos que
colisionarían con Stow. En modo `--apply`:

1. Pide confirmación salvo `--yes`.
2. Crea `~/.dotfiles-backup/<timestamp>/` con permisos `700`.
3. Mueve cada conflicto preservando su ruta relativa a `$HOME`.
4. Registra `manifest.txt`, genera `manifest.sha256` y verifica con
   `sha256sum -c`.
5. Actualiza el enlace `LATEST` y recién entonces ejecuta Stow.

Si no hay conflictos, no se crea backup. La simulación muestra los conflictos
sin tocar el sistema.

### Simulación y verificación

```bash
cd ~/dotfiles
./scripts/deploy-dotfiles.sh                  # simulación
./scripts/deploy-dotfiles.sh --apply --yes    # aplicación real
./scripts/verify.sh --repo                    # solo repositorio
./scripts/verify.sh                           # despliegue y sistema
```

`verify.sh` no repara nada: informa fallos y omisiones. `--repo` no comprueba
enlaces reales ni aplicaciones instaladas. En modo despliegue revisa enlaces,
sistema, Starship, aplicaciones, Ghostty y OpenCode, además de las
comprobaciones estáticas.

## 4. Inventario por aplicación y módulo

### Bash

- `home/.bashrc` y `home/.bash_profile` son personales y no dependen de
  archivos del escritorio.
- En shells no interactivos no se cargan aliases, prompt ni bindings.
- Carga condicional de Starship, Zoxide y fzf si existen los binarios.
- Carga `.config/bash/pacman.sh` sólo si existe y `~/.bashrc.local` para
  configuración privada.
- Funciones personales: `v`, `mkvenv`, `extract`, `mkpaths`, `gpush` y el
  conjunto `uv*`.
- No cambia el shell de login.

### Zsh

- `home/.zshenv` define XDG y `PATH` sin `compinit` ni módulos interactivos.
- `home/.zprofile` sólo aplica `umask` y refuerza `PATH`.
- `home/.zshrc` carga opciones, historial, completion, keybindings, prompt,
  aliases, funciones y `integrations/tools.zsh`.
- `.config/zsh/config/prompt.zsh` inicializa Starship una sola vez si existe y
  conserva el prompt nativo como fallback.
- `zsh-syntax-highlighting` se carga al final; los plugins se activan sólo si
  existen sus archivos.
- `local.zsh` es privado e ignorado por Git.

### Starship y prompt

- Configuración canónica: `.config/starship.toml`, enlazada como
  `~/.config/starship.toml`.
- Inicialización en `.config/zsh/config/prompt.zsh`; no se inicializa dos veces.
- Validación segura sin abrir editor:
  `VISUAL=cat EDITOR=cat timeout 10 starship config`.

### Zoxide y fzf

- Zoxide se inicializa condicionalmente en Zsh y Bash; su base vive en
  `$XDG_DATA_HOME`, fuera del repositorio.
- fzf se integra condicionalmente; en Zsh sólo se carga con TTY.
- No se agregan gestores de plugins ni frameworks Zsh.

### Git y Delta

- `home/.gitconfig` contiene preferencias personales portables, aliases y el
  helper de credenciales de `gh`.
- La identidad y ajustes por equipo viven en `~/.gitconfig.local` (no
  versionado).
- `home/.gitignore_global` es una red de seguridad contra secretos.
- `git/delta.gitconfig` se incluye con `include.path`; sólo se enlaza si
  `delta` existe en `PATH`.

### Ghostty

- Configuración canónica: `.config/ghostty/config.ghostty`, enlazada como
  `~/.config/ghostty/config.ghostty`.
- Usa `command = /usr/bin/zsh -l`, `theme = dankcolors`, blur y preferencias
  personales de tipografía, splits y atajos.
- El tema activo `~/.config/ghostty/themes/dankcolors` es local y queda fuera
  de Stow. El respaldo versionado `assets/ghostty/dankcolors` se copia como
  archivo regular sólo si falta y nunca sobrescribe un tema local existente.
- `.config/ghostty/personal.conf` es un fragmento auxiliar para un archivo
  local `~/.config/ghostty/config` gestionado por `scripts/ghostty-personal.sh`;
  no es importado por `config.ghostty`.
- Validación: `ghostty +validate-config`; `scripts/verify.sh --repo` comprueba
  que el respaldo exista fuera del paquete Stow `.config`.

### OpenCode

- Cuatro archivos versionados en `.config/opencode/`: `AGENTS.md`,
  `opencode.jsonc`, `dcp.jsonc` y `examples/opencode.omniroute.jsonc`.
- Se despliegan como enlaces individuales; el resto de
  `~/.config/opencode/` (incluido `service.json`) es runtime local.
- El paquete legado `opencode/.config/opencode/` no se despliega ni se edita.
- `dcp.jsonc` sólo queda activo si el plugin correspondiente está instalado.

### Hyprland opcional

- `.config/hypr/bindings.lua` sólo contiene overrides personales
  (`SUPER + F` ancho completo y `SUPER + ALT + F` pantalla completa).
- Se omite por defecto y se incluye con `--with-hypr`; no se asume ningún
  escritorio ni configuración base del sistema.

### Otros módulos

- `.config/bash/pacman.sh`: funciones condicionales `pacup`, `pkgs`, `pkgrm` y
  `pkgclean`.
- `scripts/ghostty-personal.sh`: utilidad auxiliar para preferencias en un
  archivo local de Ghostty; nunca edita un enlace simbólico.
- Instaladores opcionales: Addy skills, Graphify y NetBird; no se ejecutan en
  el bootstrap.

## 5. Zsh en profundidad

### Orden de carga

1. `.zshenv` (todos los shells): XDG, `PATH`, locale, `EDITOR`/`VISUAL`,
   `PAGER`.
2. `.zprofile` (login): `umask` y refuerzo de `PATH`.
3. `.zshrc` (interactivo): `fpath`, módulos, aliases, autoload, integraciones,
   `local.zsh` y `PATH` final.
4. `integrations/tools.zsh`: hooks condicionales de herramientas; se puede
   desactivar con `ZSH_NO_INTEGRATIONS=1`.

### Archivos y módulos

- `config/options.zsh`: opciones de shell e historial.
- `config/history.zsh`: historial en `~/.local/state/zsh/history` con permisos
  `600`.
- `config/completion.zsh`: `compinit` una sola vez y caché en
  `$XDG_CACHE_HOME/zsh`.
- `config/keybindings.zsh`: bindings de edición.
- `config/prompt.zsh`: Starship condicional y fallback nativo.
- `aliases/*.zsh`: system, navigation, git, development y containers.
- `functions/*`: funciones autoload (`v`, `mkvenv`, `extract`, `mkpaths`,
  `gpush`, `_uv_run`, `uv*`).
- `integrations/tools.zsh`: Starship, Zoxide, fzf, mise, bat y plugins sólo si
  existen.

### Validación

```bash
zsh -n .config/zsh/config/*.zsh .config/zsh/aliases/*.zsh \
  .config/zsh/functions/* .config/zsh/integrations/tools.zsh
```

## 6. Starship y prompt

- `.config/starship.toml` define el prompt; no hay configuración duplicada en
  Bash.
- `config/prompt.zsh` ejecuta `starship init zsh` una sola vez si el binario
  existe; si falta, el prompt nativo sigue funcionando.
- No se versionan bases de Zoxide, cachés de Starship ni archivos de estado.
- Comandos de diagnóstico:

```bash
VISUAL=cat EDITOR=cat timeout 10 starship config
TERM=xterm starship explain
TERM=xterm starship prompt
```

## 7. Scripts

| Script | Responsabilidad | Opciones principales | Riesgo |
|---|---|---|---|
| `install` | Instalador integral: paquetes, backup, preparación local, Stow y verificación | `--dry-run`, `--with-hypr`, `--help` | Alto en aplicación real: usa `sudo`, `pacman` y modifica `$HOME` |
| `bootstrap.sh` | Envoltorio de `scripts/bootstrap.sh` | Las del script interno | Bajo por sí solo |
| `scripts/bootstrap.sh` | Orquesta paquetes, despliegue y verificación | `--apply`, `--dry-run`, `--yes`, `--with-optional`, `--with-hypr`, `--no-*` | Alto sólo con `--apply` |
| `scripts/install-packages.sh` | Instala faltantes desde manifiestos oficiales | `--dry-run`, `--yes`, `--with-optional`, `--no-apps` | Alto: usa `sudo`/`pacman` |
| `scripts/deploy-dotfiles.sh` | Simula o aplica Stow y backups; copia el respaldo de Ghostty si falta | `--apply`, `--dry-run`, `--yes`, `--with-hypr` | Alto sobre `$HOME` con `--apply` |
| `scripts/verify.sh` | Comprobaciones de solo lectura | `--repo` | Bajo |
| `scripts/test.sh` | Pruebas offline en HOMEs temporales; no descarga ni compila herramientas; informa `NOT TESTED` si falta alguna | — | Bajo |
| `scripts/lib.sh` | Helpers compartidos; se carga con `source` | — | Bajo |
| `scripts/diagnose-system.sh` | Diagnóstico de solo lectura para Arch | `-h` | Bajo |
| `scripts/ghostty-personal.sh` | Bloque personal en archivo local de Ghostty | `--dry-run`, `--yes`, `--remove` | Medio |
| `scripts/install-addy-skills.sh` | Instala skills fijadas de Addy | `--dry-run`, `--yes`, `--all`, `--skill`, `--list` | Medio |
| `scripts/install-graphify.sh` | Instala Graphify con uv/pipx | `--dry-run`, `--version`, `--configure` | Medio |
| `scripts/install-netbird.sh` | Instala NetBird desde AUR | `--dry-run`, `--update` | Alto: AUR |

`bootstrap.sh` y `deploy-dotfiles.sh` simulan por defecto. `install` simula solo
con `--dry-run`; durante la Tarea 05C se validó `./install --dry-run`, sin
ejecutar Pacman real ni instalar paquetes en el sistema. El despliegue Stow real
ya estaba completado y se conservó; `deploy-dotfiles.sh` admite `--backup-only`
para separar el respaldo de conflictos del despliegue.

## 8. Paquetes

- `packages/base.txt`: `stow`, `git`, `curl`, `jq`, `7zip`, `unzip`, `zsh`.
- `packages/common.txt`: `bash-completion`, `ripgrep`, `fzf`, `fd`, `bat`,
  `eza`, `zoxide`, `starship`, `tmux`, `neovim`, `tree`, `python`,
  `git-delta`, `github-cli`, `uv`, `mise`, `rust`, `podman`,
  `git-filter-repo`.
- `packages/apps.txt`: `ghostty`, `opencode`, `obsidian`.
- `packages/optional.txt`: `zed`, `go`, `obs-studio`.

Los manifiestos se validan sin duplicados y contra los repositorios oficiales
(`pacman -Si`) en `scripts/test.sh`. `./install` instala solo faltantes; la
actualización completa con `pacman -Syu` requiere confirmación explícita y no
se ejecuta de forma implícita.

## 9. Configuración externa y runtime

Fuera del repositorio y de Stow:

- `~/.config/niri/config.kdl`, `~/.config/niri/` y archivos del entorno
  gráfico local.
- `~/.config/greetd` y configuración del gestor de sesión.
- `~/.config/ghostty/themes/dankcolors` activo y otros temas locales; sólo el
  respaldo `assets/ghostty/dankcolors` está versionado y se copia si falta.
- `~/.config/opencode/service.json`, `auth.json`, sesiones, logs y caché.
- `~/.config/zsh/local.zsh`, `~/.gitconfig.local`, `~/.bashrc.local`.
- `~/Documents/AI-RAG/`.

Regla de frontera: si una aplicación regenera un archivo, no se incorpora al
repositorio ni se enlaza con Stow sin una decisión explícita. El respaldo de
Ghostty es una copia estática de arranque: no sustituye ni sobrescribe el tema
activo generado.

## 10. Seguridad y privacidad

- Sin secretos, tokens, credenciales, sesiones ni runtime versionado.
- `scripts/verify.sh` busca archivos sensibles y patrones de claves en árbol e
  historia; imprime rutas o commits, nunca valores.
- Los backups se crean con permisos `700` y manifiesto SHA-256 verificado.
- No se usa `stow --adopt`, `git add .`, pushes ni reescrituras de historia sin
  autorización. `sudo` solo se usa desde `./install` o scripts explícitos con
  autorización y confirmación.
- `~/.config/opencode/service.json` se trata sólo por metadatos; nunca se lee
  ni se copia.
- La historia local fue saneada con `git-filter-repo`: las coincidencias AWS
  revocadas se reemplazaron por `REDACTED_REVOKED_AWS_CREDENTIAL`. No se crearon
  bundles, mirrors ni copias de la historia comprometida; el backup previo al
  filtro contiene solo archivos de trabajo y metadatos. `git fsck --full` pasó
  y el escaneo de todos los objetos no encuentra `AKIA`. Durante el saneamiento
  no se ejecutó `fetch` ni `push`; el remoto `origin` conserva su URL y la
  publicación posterior se hace con push normal sin force. La limpieza local no
  alcanza clones, forks ni copias remotas.

## 11. Pruebas y diagnóstico

- `scripts/test.sh`: sintaxis Bash/Zsh, ShellCheck si existe, JSONC,
  manifiestos, invariantes, instalador `./install --dry-run`, Stow, despliegue
  temporal, conflictos, simulación, `--with-hypr`, runtime Zsh, reubicación,
  Ghostty auxiliar y `verify --repo`. Es estrictamente offline: nunca descarga
  ni compila GNU Stow ni otras herramientas; si falta una herramienta o binario
  requerido, la prueba se registra como `NOT TESTED` y el resumen lo indica.
- `scripts/verify.sh --repo`: validación estática del repositorio y simulación
  Stow en un HOME temporal.
- `scripts/verify.sh`: lo anterior más enlaces reales, sistema, Starship, apps,
  Ghostty y OpenCode.
- `scripts/diagnose-system.sh`: lectura del sistema (actualizaciones, kernel,
  firmware, GPU, contenedores, red, Bluetooth y shell).

## 12. Procedimientos frecuentes

### Agregar una configuración

1. Crear el archivo dentro de `home/` o `.config/<app>/` según su target.
2. Evitar rutas `/home/<usuario>`, secretos y valores runtime.
3. Simular con `./scripts/deploy-dotfiles.sh`.
4. Si corresponde una exclusión condicional, actualizar `lib.sh`, el script y
   las pruebas.
5. Ejecutar `./scripts/test.sh` y `./scripts/verify.sh --repo`.

### Agregar una función o alias Zsh

1. Crear el archivo en `.config/zsh/functions/` o `aliases/`.
2. Si es función autoload, agregarla a `autoload -Uz` en `home/.zshrc`.
3. Si es integración opcional, cargarla sólo si existe el binario o archivo y
   dejar `zsh-syntax-highlighting` al final.

### Backup manual

```bash
umask 077
B="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)-motivo"
mkdir -p "$B"
# copiar archivos afectados conservando rutas relativas
(cd "$B" && find . -type f ! -name manifest.sha256 -print0 |
  sort -z | xargs -0 sha256sum >manifest.sha256 && sha256sum -c manifest.sha256)
```

### Instalación integral

```bash
cd ~/dotfiles
./install --dry-run          # revisar sistema, paquetes, conflictos y Stow
./install                    # confirmar actualización/instalación y sudo
./install --with-hypr        # incluir Hyprland opcional
```

### Saneamiento de historia local

Procedimiento ejecutado con `git-filter-repo` (nunca `filter-branch`):

1. Identificar rutas/commits afectados sin imprimir valores.
2. Respaldar solo archivos de trabajo en `~/.dotfiles-backup/` con manifiesto
   SHA-256; no crear bundles ni mirrors de la historia.
3. Reemplazar coincidencias por `REDACTED_REVOKED_AWS_CREDENTIAL` mediante un
   callback de blobs que cubre también archivos binarios.
4. Restaurar el árbol de trabajo y verificar sus hashes contra el backup.
5. Expirar reflogs, ejecutar `git gc --prune=now`, `git fsck --full` y escanear
   commits alcanzables y todos los objetos en busca del patrón eliminado.
6. Conservar la configuración de `origin` sin hacer `fetch` ni `push`.

### Despliegue seguro

```bash
cd ~/dotfiles
./scripts/deploy-dotfiles.sh                 # revisar conflictos
./scripts/deploy-dotfiles.sh --apply --yes   # tras autorización
./scripts/verify.sh
```

### Documentación

Cargar el skill
[`.agents/skills/documentacion-tecnica-es/SKILL.md`](../.agents/skills/documentacion-tecnica-es/SKILL.md)
y actualizar `README.md`, `docs/architecture.md`, `docs/inventory.md` y el
documento específico del componente.

## 13. Estado actual y pendientes

- Despliegue Stow real de `home` y `.config` ejecutado con el contrato
  `--apply` y conservado sin cambios; estado final en
  [inventory.md](inventory.md).
- `./install` está implementado y validado con `--dry-run` y con dos ejecuciones
  completas en un `HOME` temporal vacío. En la auditoría del 2026-12-31 todos
  los paquetes requeridos de `base`, `common` y `apps` estaban instalados,
  incluidos `git-delta`, `git-filter-repo`, `uv`, `mise`, `rust`, `podman` y
  `opencode`; los opcionales `zed` y `obs-studio` no están instalados pero sí
  disponibles en los repositorios oficiales. No se ejecutó `./install` real
  sobre el sistema ni se modificaron paquetes.
- Historia local de Git saneada: reemplazo por
  `REDACTED_REVOKED_AWS_CREDENTIAL`, HEAD base de la auditoría
  `54c7eea774e93bc1e2b3605cc9bfc010579f1825`, sin coincidencias `AKIA` en
  commits alcanzables ni en todos los objetos; `git fsck --full` sin errores.
  No se creó historia nueva de backup; durante el saneamiento no se ejecutó
  `fetch` ni `push`.
- Ghostty conserva el respaldo `assets/ghostty/dankcolors`; el despliegue lo
  copia como archivo regular sólo si falta el tema local y no lo administra con
  Stow.
- `scripts/test.sh` quedó estrictamente offline: se retiró la descarga y
  compilación de GNU Stow; si `stow` falta, la simulación y las pruebas que lo
  requieren se informan como `NOT TESTED`.
- La identidad Git que había quedado fijada en `home/.gitconfig` se retiró del
  repositorio para respetar la regla de identidad local; el archivo previo está
  respaldado en `~/.dotfiles-backup/20261231-221342-task-master-gitconfig/` y la
  identidad debe configurarse en `~/.gitconfig.local`.
- Documentación y scripts sin referencias heredadas al escritorio anterior;
  documentación en español uniforme con skill del repositorio.
- La limpieza local no elimina copias en remotos, forks o clones externos.
- No se probaron todas las variantes de Arch Linux; la validación se realizó en
  CachyOS con GNU Stow 2.4.1.
