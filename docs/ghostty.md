# Ghostty

Reglas obligatorias: [`../AGENTS.md`](../AGENTS.md). Mapa técnico:
[architecture.md](architecture.md). Estado real: [inventory.md](inventory.md).

## Configuración canónica

- Archivo fuente: `.config/ghostty/config.ghostty`.
- Se despliega como enlace individual en `~/.config/ghostty/config.ghostty`
  mediante el paquete Stow `.config`.
- No existe un `~/.config/ghostty/config` activo. Ese archivo es opcional y
  local; no se versiona ni se enlaza con Stow.
- Ghostty ejecuta `command = /usr/bin/zsh -l` para usar Zsh de login.

Preferencias principales:

- Tipografía `GoogleSansCode Nerd Font`, tamaño 11, padding 10/8.
- `window-theme = ghostty`, `window-decoration = false`,
  `background-blur = 32`, `cursor-style = block`, blink desactivado.
- `shell-integration = detect` con `no-cursor,sudo,title`,
  `copy-on-select = false`, `scrollback-limit-lines = 10000`.
- Opciones de splits no enfocados, `gtk-titlebar = false`,
  `gtk-single-instance = true` y atajos personales.
- Tema: `theme = dankcolors`.

## Tema local y respaldo versionado

El tema activo `~/.config/ghostty/themes/dankcolors` es un archivo local
generado por el entorno gráfico. No se administra con Stow ni se enlaza al
repositorio. Si el entorno lo regenera, Ghostty lo toma al iniciar y el
repositorio no cambia.

El repositorio conserva un respaldo del tema en `assets/ghostty/dankcolors`.
`scripts/deploy-dotfiles.sh` (y por lo tanto `./install`) lo copia como archivo
regular de modo `644` en `~/.config/ghostty/themes/dankcolors` sólo si ese
archivo no existe; si existe, aunque sea un enlace, no lo modifica. El respaldo
proviene del blob histórico de `e8e5c3e` y coincide byte a byte con el tema
local verificado el 2026-12-31.

En otra máquina Arch/CachyOS, el despliegue crea el tema de respaldo si falta y
`theme = dankcolors` resuelve sin depender de un archivo previo. Si el entorno
local genera después su propio tema, los despliegues posteriores lo preservan.

## Fragmento auxiliar

`.config/ghostty/personal.conf` es un fragmento de preferencias personales sin
claves de tema ni color. `scripts/ghostty-personal.sh` puede agregar o quitar un
bloque marcado en un archivo local `~/.config/ghostty/config`; nunca edita un
enlace simbólico y no forma parte del despliegue canónico.

```bash
./scripts/ghostty-personal.sh --dry-run
./scripts/ghostty-personal.sh --yes
./scripts/ghostty-personal.sh --yes --remove
```

## Validación

```bash
ghostty +validate-config
ghostty +show-config --no-pager
```

`scripts/verify.sh` ejecuta `ghostty +validate-config` en modo despliegue y
verifica que `personal.conf` no contenga claves de tema o color.

## Archivo local `~/.config/ghostty/config`

Si otra herramienta o una configuración previa crea un archivo local
`~/.config/ghostty/config`, Ghostty puede leerlo además de `config.ghostty`.
Revisar su contenido y conservarlo en backup antes de editarlo; no convertirlo
en enlace al repositorio sin actualizar la arquitectura y las pruebas.
