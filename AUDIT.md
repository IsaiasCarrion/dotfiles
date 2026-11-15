# Auditoría y estado final — Omarchy 4.5

Fecha: 2026-11-15. Alcance: `~/dotfiles`, su despliegue GNU Stow y la
integración con Omarchy 4.5.0-3 (Arch Linux, Hyprland 0.56.2, Wayland).

## 1. Resumen ejecutivo

El repositorio está limpio, desplegado y probado. Omarchy conserva la propiedad
de Hyprland, Ghostty, Starship, Bash base, Git base, OpenCode base y Docker. El
repo solo aporta capas personales mediante paquetes Stow pequeños.

Estado actual:

- 5 paquetes Stow desplegados: `bash`, `bash-arch`, `git`, `opencode`, `hypr`.
- 10 enlaces válidos; ninguno roto.
- `git-delta` no se despliega porque `delta` no está instalado.
- Keybindings: `Super+F` = full width; `Super+Alt+F` = fullscreen real.
- 57 pruebas pasaron, 0 fallaron, 1 omitida (ShellCheck no instalado).
- **Pendiente crítico:** reescribir el historial público para eliminar claves
  SSH antiguas y rotarlas. No se ejecutó ni se actualizó GitHub.

## 2. Estado inicial y problemas corregidos

| # | Problema | Impacto | Corrección |
|---|---|---|---|
| 1 | Restos de CachyOS/DMS/Fedora en scripts y docs | Instrucciones incorrectas | Eliminados; reemplazados por guías de Omarchy 4.5 |
| 2 | Paquetes Stow `ghostty` y `starship` | Competían con archivos de Omarchy | Eliminados; Omarchy conserva la propiedad |
| 3 | `.bashrc` reinicializaba Starship/zoxide/fzf | Duplicación y errores | Carga `env-bootstrap` y `default/bash/rc` una vez |
| 4 | Git duplicaba identidad y configuración base | Precedencia confusa | `.gitconfig` es complemento; identidad en Omarchy |
| 5 | OpenCode se trataba como paquete pacman | Segunda copia frente a mise | Instalador omite `gh`, `opencode`, `uv` de mise |
| 6 | Documentación decía que Stow no estaba instalado | Estado falso | Actualizada al despliegue real |
| 7 | Rollback interpretaba encabezados como pares | Podía copiar a rutas incorrectas | Filtra solo respaldos dentro del backup |
| 8 | Historial con claves SSH privadas | Exposición pública | Backup y plan preparados; reescritura pendiente |
| 9 | `LATEST` apuntaba a un backup viejo | Recuperación confusa | Apunta al backup más reciente (`hypr`) |
| 10 | Keybindings de full width/fullscreen invertidos | Comportamiento no deseado | `hypr/bindings.lua` con `o.rebind` |

## 3. Propiedad de configuraciones

### Omarchy administra

- Hyprland base (`/usr/share/omarchy/default/hypr` y
  `/usr/share/omarchy/config/hypr`), shell de Omarchy, temas y barra.
- Ghostty (`~/.config/ghostty/config` y tema dinámico).
- Starship (`~/.config/starship.toml` e init de Bash).
- Bash base (`/usr/share/omarchy/default/bash/{env-bootstrap,rc}`).
- Git base (`~/.config/git/config`).
- OpenCode base (`~/.config/opencode/opencode.json`, `cli.json`,
  `service.json`).
- Docker, `yay`, `mise`, `gh`, `opencode`, `uv` y utilidades de terminal.

### El repositorio administra

| Paquete | Archivos | Notas |
|---|---|---|
| `bash` | `.bashrc`, `.bash_profile` | Carga Omarchy y agrega funciones personales |
| `bash-arch` | `pacman.sh` | `pacup`, `pkgs`, `pkgrm`, `pkgclean` |
| `git` | `.gitconfig`, `.gitignore_global` | Complemento; identidad no versionada |
| `opencode` | `opencode.jsonc`, `dcp.jsonc`, `AGENTS.md`, plantilla | Se fusiona sobre la base |
| `hypr` | `bindings.lua` | Solo overrides; no reemplaza defaults |

## 4. GNU Stow desplegado

```
~/.bashrc                                      -> dotfiles/bash/.bashrc
~/.bash_profile                                -> dotfiles/bash/.bash_profile
~/.config/bash/pacman.sh                       -> dotfiles/bash-arch/.config/bash/pacman.sh
~/.gitconfig                                   -> dotfiles/git/.gitconfig
~/.gitignore_global                            -> dotfiles/git/.gitignore_global
~/.config/opencode/AGENTS.md                   -> dotfiles/opencode/.../AGENTS.md
~/.config/opencode/dcp.jsonc                   -> dotfiles/opencode/.../dcp.jsonc
~/.config/opencode/opencode.jsonc              -> dotfiles/opencode/.../opencode.jsonc
~/.config/opencode/opencode.omniroute.example.jsonc -> dotfiles/opencode/.config/opencode/opencode.omniroute.example.jsonc
~/.config/hypr/bindings.lua                    -> dotfiles/hypr/.config/hypr/bindings.lua
```

`.stowrc` usa `--no-folding`. No se usó `stow --adopt`, `-D` ni `-R` durante
esta fase. La simulación posterior al despliegue no muestra cambios pendientes.

`git-delta` queda omitido: `delta` no está instalado y el `include` de
`~/.config/git/delta.gitconfig` se ignora sin error. No hay `core.pager`
definido; Git usa `less`.

## 5. Bash, Git y OpenCode

- `bash/.bashrc`: carga `env-bootstrap` siempre, corta si no es interactivo,
  carga `default/bash/rc` una vez y agrega solo lo personal. No duplica
  Starship, zoxide ni fzf.
- `bash/.bash_profile`: carga `.bashrc` una vez.
- Git: identidad desde Omarchy; helper `!gh auth git-credential`; includes
  opcionales `delta` y `~/.gitconfig.local`.
- OpenCode: base de Omarchy intacta; `opencode.jsonc` se fusiona encima.
- DCP 3.2.0 está declarado una sola vez, con `autoUpdate: false`, y cacheado en
  `~/.cache/opencode/npm/@tarquinen/opencode-dcp@3.2.0`. No se versiona la
  caché. Ponytail 4.7.3 es V1-only y no se usa.

## 6. Hyprland: keybindings

Archivo versionado: `hypr/.config/hypr/bindings.lua`, cargado por
`~/.config/hypr/hyprland.lua` después de los defaults de Omarchy.

```lua
o.rebind("SUPER + F", "Full width", hl.dsp.window.fullscreen({ mode = "maximized" }))
o.rebind("SUPER + ALT + F", "Full screen", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
```

Verificación:

- `hyprctl reload` → `ok`.
- `hyprctl configerrors` → vacío.
- `hyprctl binds -j`: `Super+F` = `Full width` (una sola entrada), `Super+Alt+F`
  = `Full screen` (una sola entrada). No quedan bindings duplicados.
- Dispatcher probado en una ventana temporal: `maximized` → `fullscreen=1` y
  vuelve a 0; `fullscreen` → `fullscreen=2` y vuelve a 0.
- `wtype` no disparó los binds (el teclado virtual no se comporta como teclado
  físico en esta sesión); por eso la prueba fue registro + dispatcher, no
  pulsación sintética.

## 7. Seguridad e historial

Estado actual del árbol: sin claves privadas, `.env`, `service.json` ni
`auth.json` versionados.

Hallazgo crítico: el historial público contiene dos claves SSH OpenSSH
distintas, sin cifrar, en cuatro rutas históricas (dos pares duplicados entre
`i3/` y `OldFiles/`). Fueron introducidas en 2022, eliminadas del árbol en 2025
y siguen en commits ancestros. No se reproducen aquí sus rutas ni contenido para
no ampliar la exposición; están en el informe privado de la sesión.

Preparación realizada:

- Backup completo fuera del repo:
  `~/.dotfiles-history-backup/20261115-081124/` (modo 700, archivos 600).
- Incluye mirror bare, bundle `--all`, árbol de trabajo y manifiestos.
- Verificado: `git fsck --full` limpio, `git bundle verify` OK, HEAD del mirror
  coincide con `0c3ff98`, refs idénticas.
- `git-filter-repo` **no está instalado**; está disponible en `extra`
  (2.47.0-3). No se instaló.
- Plan exacto en el backup (`PLAN.md`). No se ejecutó la reescritura ni ningún
  `push --force`.

Pendiente de autorización:

1. Instalar `git-filter-repo`.
2. Reescribir solo las cuatro rutas con `--invert-paths`.
3. Verificar que no queden objetos ni refs con esas rutas.
4. Rotar/revocar las claves SSH afectadas.
5. Actualizar GitHub con `git push --force-with-lease origin master`.
6. Avisar a otros clones: deben re-clonar o hacer reset.

La reescritura cambia todos los hashes y GitHub puede conservar objetos antiguos
hasta su recolección. Rotar las claves es obligatorio aunque se limpie el
historial.

## 8. Backups

| Backup | Contenido | Permisos |
|---|---|---|
| `20261114-074343-bash` | `.bashrc`, `.bash_profile`, `original-files/`, manifiesto | 700 |
| `20261114-074832-global` | solo manifiesto; no hubo conflictos | 700 |
| `20261115-080708` | `bindings.lua` original y manifiesto | 700 |
| `LATEST` | apunta a `20261115-080708` | enlace |

Los originales de Bash y el `bindings.lua` se conservan; no se borraron. El
procedimiento de vuelta atrás está en [docs/stow.md](docs/stow.md), recorre
todos los backups y filtra encabezados y líneas informativas.

## 9. Pruebas ejecutadas

| Comprobación | Resultado |
|---|---|
| `bash -n` sobre scripts y configs Bash | 15/15 OK |
| JSONC de OpenCode | 3/3 válidos |
| `./scripts/test.sh` | 57 pasaron, 0 fallaron, 1 omitida |
| Simulación Stow en HOME temporal | limpia |
| Despliegue real en HOME temporal | OK |
| Idempotencia del despliegue | OK (sin enlaces nuevos) |
| Respaldo de conflicto | OK |
| Dry-run sin efectos | OK |
| Ghostty: tema dinámico preservado y bloque personal idempotente | OK |
| `stow -n` en el HOME real | sin cambios pendientes |
| 10 enlaces reales | 10/10 válidos |
| `hyprctl reload` / `configerrors` | OK / vacío |
| Bindings `Super+F` y `Super+Alt+F` | únicos y con descripción correcta |
| Dispatchers `maximized` y `fullscreen` | `fullscreen=1` y `2`, toggle OK |
| Archivos base de Omarchy | regulares e intactos |
| `git diff --check` | OK |
| Secretos en el árbol actual | ninguno |

Omitidas:

- ShellCheck: no instalado; no se agregó como dependencia.
- `verify.sh` independiente: `test.sh` ya ejecuta `verify.sh --repo`. No se
  repitió para no volver a consultar la caché de OpenCode.
- Prueba de pulsación física de teclas: no se enviaron eventos reales; se
  validaron registro y dispatcher.

## 10. Estado Git y pendientes

- Rama `master`; el remoto sigue en la historia antigua.
- Los cambios de esta fase se commitearán localmente, sin push.
- No se modificó GitHub, no se reescribió historia y no se rotaron claves.
- No se instalaron paquetes nuevos.
- No se restauró ningún backup.
- El repo no se declara terminado hasta completar la limpieza histórica y la
  actualización remota autorizada.

## 11. Comandos de referencia

```bash
# Estado y simulación
cd ~/dotfiles
git status
stow -n -v -t "$HOME" bash bash-arch git opencode hypr
./scripts/test.sh

# Recarga segura de Hyprland
hyprctl reload
hyprctl configerrors
hyprctl binds -j | jq '.[] | select((.key|ascii_downcase)=="f") | {modmask,description}'

# Limpieza histórica: NO ejecutar sin autorización
# Ver ~/.dotfiles-history-backup/20261115-081124/PLAN.md
```
