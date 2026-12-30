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

## Tema local

El tema `~/.config/ghostty/themes/dankcolors` es un archivo local generado por
el entorno gráfico. No se copia al repositorio, no se versiona y no se administra
con Stow. Si el entorno lo regenera, Ghostty lo toma al iniciar sin modificar el
repositorio.

En otra máquina Arch/CachyOS que no tenga ese tema local, `theme = dankcolors`
no resolverá hasta crear un tema con ese nombre o adaptar el archivo en esa
máquina.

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
