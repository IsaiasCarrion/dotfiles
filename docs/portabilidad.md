# Portabilidad entre distribuciones y especificidad de máquina

Reglas obligatorias: [`../AGENTS.md`](../AGENTS.md). Mapa técnico:
[architecture.md](architecture.md). Estado local:
[cachyos-niri.md](cachyos-niri.md).

## Capas del repositorio

### Portable (Arch Linux y derivados)

- `home/.zshenv`, `home/.zprofile`, `home/.zshrc` y `.config/zsh/`: Zsh modular
  sin frameworks; las integraciones opcionales (Starship, Zoxide, fzf, mise,
  bat y plugins) se activan sólo si existen los binarios o archivos.
- `.config/starship.toml`: configuración canónica del prompt, enlazada como
  `~/.config/starship.toml`; el init está en `.config/zsh/config/prompt.zsh`.
- `home/.bashrc`, `home/.bash_profile`, `.config/bash/pacman.sh` y
  `home/.gitconfig`, `home/.gitignore_global`: Bash y Git con integraciones
  condicionales.
- `.config/opencode/`: configuración portable de OpenCode; el estado local
  (`service.json`, sesiones, caché) queda fuera del repositorio.
- `.config/ghostty/config.ghostty`: configuración personal de Ghostty con
  `command = /usr/bin/zsh -l` y `theme = dankcolors`. Incluye el respaldo
  versionado `assets/ghostty/dankcolors`; el despliegue lo instala si falta el
  tema local. La ruta `/usr/bin/zsh` es la de Arch/CachyOS.
- `.config/hypr/bindings.lua`: opcional, sólo se despliega con `--with-hypr`.
- Los archivos versionados no deben contener rutas `/home/<usuario>` ni
  secretos.

### Específico de esta máquina

- Entorno gráfico local (Niri y componentes asociados), greetd y archivos
  generados: fuera de Stow y del repositorio.
- Temas y configuraciones generadas por aplicaciones, incluidas las de
  `~/.config/ghostty/themes/`, GTK u otras herramientas. El tema activo de
  Ghostty queda fuera de Stow; el respaldo versionado en `assets/ghostty/` sólo
  se copia si falta y nunca sobrescribe el archivo local.
- Kernel CachyOS, GPU NVIDIA/AMD, bootloader y particiones: fuera de alcance.
- Archivos privados locales: `~/.gitconfig.local`,
  `~/.config/zsh/local.zsh`, `~/.bashrc.local`.
- Runtime de OpenCode: `~/.config/opencode/service.json`, `auth.json`,
  sesiones, logs y caché.

## Reglas de portabilidad

1. En otra máquina Arch/CachyOS, clonar el repositorio y simular siempre antes
   de aplicar:
   ```bash
   cd ~/dotfiles
   ./scripts/deploy-dotfiles.sh
   # Sólo tras revisar conflictos y autorizar:
   ./scripts/deploy-dotfiles.sh --apply --yes
   ```
2. Si no existe el tema local `dankcolors`, el despliegue copia el respaldo
   versionado `assets/ghostty/dankcolors` como archivo regular y `theme =
   dankcolors` resuelve. Si ya existe un tema local, se preserva intacto.
3. `hypr/bindings.lua` se omite salvo `--with-hypr`; `git/delta.gitconfig` se
   omite si `delta` no existe.
4. Mantener `--no-folding` para que los directorios reales de `$HOME` no
   terminen dentro del repositorio.
5. Los backups van fuera del repositorio en
   `~/.dotfiles-backup/<timestamp>/` con permisos `700` y manifiesto SHA-256
   verificado.
6. La limpieza de la historia local de Git no se replica en remotos, forks ni
   clones externos; cada copia debe revisarse por separado.

## Validación

- `./scripts/test.sh`: pruebas offline en HOMEs temporales, sin descargar ni
  compilar herramientas; si falta una herramienta se informa `NOT TESTED`.
- `./scripts/verify.sh --repo`: repositorio y simulación Stow.
- `./scripts/verify.sh`: enlaces reales, sistema, Starship, apps, Ghostty y
  OpenCode.
