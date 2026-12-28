# Aplicaciones

Ghostty, OpenCode y Obsidian están en `packages/apps.txt` y se instalan desde
los **repositorios oficiales** de Arch. Zed es **opcional**: está en
`packages/optional.txt` y solo se instala con `--with-optional` (o a mano con
`pacman`). No hay instaladores remotos, AppImages administrados ni paquetes
Flatpak obligatorios.

Omarchy ya trae **Obsidian**, **Ghostty**, **OpenCode** y el CLI de GitHub.
En Omarchy 4.6+ se instalan como paquetes pacman; versiones anteriores los
proveían mediante mise (`/etc/mise/conf.d/omarchy-tools.toml`). El instalador
omite cualquier paquete que ya esté instalado o que mise provea; los manifiestos
lo conservan para instalaciones de Arch puro y CachyOS. Zed no forma parte de la
imagen base y no es necesario para ninguna configuración de este repositorio;
si falta, `verify.sh` lo informa pero no marca un fallo.

## Ghostty

- Paquete: `ghostty` (`extra`).
- La configuración y el tema son **de Omarchy**: `~/.config/ghostty/config` y
  `~/.local/state/omarchy/current/theme/ghostty.conf`.
- Este repo **no** versiona ni enlaza Ghostty. Las preferencias personales
  opcionales se aplican con `scripts/ghostty-personal.sh`; ver
  [ghostty.md](ghostty.md).

```bash
ghostty --version
ghostty +validate-config
```

## Zed

- Paquete: `zed` (`extra`), opcional (`packages/optional.txt`). En este equipo
  **no está instalado** actualmente y `verify.sh` lo informa como opcional.
- Se instala con `./scripts/install-packages.sh --with-optional` o
  `sudo pacman -S zed` (o `./bootstrap.sh --with-optional`).
- Datos personales: `~/.config/zed/` y `~/.local/share/zed/` **no se tocan**.
- El repositorio no versiona configuración de Zed; si más adelante querés
  administrarla, creá un paquete Stow aparte después de revisar que no tenga
  claves ni rutas privadas.

```bash
zeditor --version
```

En Arch el paquete `zed` instala `/usr/bin/zeditor`; `~/.bashrc` crea el alias
`zed` solo si ese nombre no existe. Omarchy define `EDITOR` con
`omarchy-launch-editor --inline`, que abre el editor configurado en Omarchy.

## OpenCode

- Paquete: `opencode` (`extra`, V2). En este equipo está instalado por pacman;
  si una versión de Omarchy lo provee por mise, el instalador no lo duplica.
- Configuración del repo: `opencode/.config/opencode/*.jsonc` y `AGENTS.md`.
- Omarchy aporta `~/.config/opencode/opencode.json` y `cli.json`; el repo se
  fusiona sobre ellos sin reemplazarlos. Detalle: [opencode.md](opencode.md).

```bash
opencode --version
opencode plugin list
```

## Obsidian

- Paquete: `obsidian` (`extra`); ya viene en Omarchy.
- Datos personales y vaults: no los crea, mueve ni modifica este repositorio.

```bash
obsidian --version
```

## OBS Studio (opcional)

`obs-studio` está en `packages/optional.txt` y solo se instala con:

```bash
./bootstrap.sh --with-optional
# o
./scripts/install-packages.sh --with-optional
```

## Contenedores

Omarchy instala Docker por defecto. Este repositorio **no** lo reinstala, no lo
habilita y no agrega al usuario al grupo `docker` (equivale a root). Si preferís
Podman rootless:

```bash
./scripts/install-packages.sh --with-optional   # incluye podman
podman info
```

No hay un script de instalación de Docker en el repo: sería redundante en
Omarchy.

## NetBird (opcional, AUR)

NetBird no está en los repositorios oficiales:

```bash
./scripts/install-netbird.sh --dry-run
./scripts/install-netbird.sh
```

Omarchy incluye `yay`; el script detecta `paru`/`yay` y no instala un helper.
Nunca ejecuta `netbird up` ni maneja setup keys.

## Resumen

| Aplicación | Integración | Instalación | Actualización |
|---|---|---|---|
| Ghostty | Omarchy (tema/config) | `apps.txt` solo si falta | `omarchy update` |
| Zed | Opcional (sin config del repo) | `--with-optional` o `pacman -S zed` | `omarchy update` |
| OpenCode | Repo + base de Omarchy | pacman o mise (`apps.txt`) | `omarchy update` |
| Obsidian | Omarchy | `apps.txt` solo si falta | `omarchy update` |
| OBS Studio | Opcional | `--with-optional` | `omarchy update` |
| Podman | Opcional | `--with-optional` | `omarchy update` |
| NetBird | Opcional AUR | `install-netbird.sh` | `install-netbird.sh --update` |

Inventario de paquetes, plugins y estado local: [inventory.md](inventory.md).
