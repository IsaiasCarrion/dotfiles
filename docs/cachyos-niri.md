# Entorno local: CachyOS + Niri + Ghostty + Zsh

Reglas obligatorias: [`../AGENTS.md`](../AGENTS.md). Mapa técnico:
[architecture.md](architecture.md). Estado verificado:
[inventory.md](inventory.md).

## Sistema validado

- Distribución: **CachyOS** (Arch Linux compatible).
- Sesión gráfica: **Niri** iniciada mediante `greetd`.
- Terminal: **Ghostty**.
- Shell interactivo configurado: **Zsh**.
- Despliegue: **GNU Stow 2.4.1** con enlaces individuales.

No se probaron todas las variantes de Arch Linux; este es el entorno donde se
ejecutaron las pruebas y el despliegue real.

## Frontera del repositorio

El repositorio administra únicamente:

- Archivos de `home/` en `$HOME` (Bash, Zsh, Git).
- Archivos de `.config/` en `~/.config` (Bash, Ghostty, Git opcional, Hyprland
  opcional, OpenCode, Starship y Zsh).

Quedan fuera de Stow y no se modifican desde este repositorio:

- Configuración y archivos generados de Niri, `greetd` y el entorno gráfico
  local.
- Atajos de teclado del escritorio, del terminal y del sistema.
- Temas generados, incluidos los de Ghostty, GTK y otras aplicaciones.
- Runtime de OpenCode (`service.json`, `auth.json`, sesiones, logs, caché).
- Archivos privados `~/.gitconfig.local`, `~/.config/zsh/local.zsh` y
  `~/.bashrc.local`.
- `~/Documents/AI-RAG/`.

## Ghostty en este equipo

- Configuración canónica enlazada:
  `~/.config/ghostty/config.ghostty` -> `~/dotfiles/.config/ghostty/config.ghostty`.
- Tema activo local: `~/.config/ghostty/themes/dankcolors`, fuera de Stow y
  generado por el entorno. El respaldo versionado es
  `assets/ghostty/dankcolors`; el despliegue sólo lo copia si falta.
- `~/.config/ghostty/config` no está activo.
- Validación: `ghostty +validate-config`.

Ver [ghostty.md](ghostty.md).

## Backups

Los backups viven en `~/.dotfiles-backup/<timestamp>/` con permisos `700` y
manifiesto SHA-256 verificado. `LATEST` apunta al último backup verificado
(`20261230-080316`, con los archivos locales de `$HOME` en conflicto); los
backups anteriores se conservan sin modificar.

Para restaurar un archivo, copiarlo desde el backup correspondiente tras
verificar que no existan cambios concurrentes. Para retirar los enlaces Stow
gestionados:

```bash
cd ~/dotfiles
stow -D -v home
stow -D -v --ignore='^hypr($|/)' --ignore='^git/delta\.gitconfig$' \
  -t "$HOME/.config" .config
```

No borrar backups anteriores ni tocar archivos del escritorio local.

## Verificación local

```bash
cd ~/dotfiles
./scripts/test.sh
./scripts/verify.sh --repo
./scripts/verify.sh
./scripts/diagnose-system.sh
```
