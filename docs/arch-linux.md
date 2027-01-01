# Arch Linux: qué administra el sistema y qué administra el repositorio

Reglas obligatorias: [`../AGENTS.md`](../AGENTS.md). Mapa técnico:
[architecture.md](architecture.md). Estado real: [inventory.md](inventory.md).

## Sistema base

Arch Linux (o un derivado compatible como CachyOS) administra:

- Kernel, bootloader, particiones, firmware y controladores.
- `pacman`, repositorios oficiales y actualizaciones del sistema.
- Entorno gráfico, gestor de sesión, temas generados y servicios del sistema.
- Shell de login definido en `/etc/passwd`.
- Paquetes base como `bash`, `git`, `curl`, `sudo` y `ca-certificates`.

El repositorio no reinstala ni reconfigura esos componentes. Las operaciones
de sistema se documentan en [post-install.md](post-install.md) y
[reinstall.md](reinstall.md), pero no se ejecutan automáticamente.

## Qué administra el repositorio

| Paquete Stow | Destino | Contenido |
|---|---|---|
| `home` | `$HOME` | `.bashrc`, `.bash_profile`, `.gitconfig`, `.gitignore_global`, `.zshenv`, `.zprofile`, `.zshrc` |
| `.config` | `$HOME/.config` | `bash/`, `ghostty/`, `git/`, `hypr/` (opcional), `opencode/`, `starship.toml`, `zsh/` |

El respaldo del tema de Ghostty vive en `assets/ghostty/dankcolors`, fuera de
Stow; el despliegue lo copia como archivo local sólo si falta.

Reglas:

- Stow crea enlaces individuales con `--no-folding`; los directorios de
  `$HOME` siguen siendo reales.
- `hypr/` se omite salvo `--with-hypr`.
- `git/delta.gitconfig` se omite si `delta` no existe.
- El paquete legado `opencode/` de la raíz no se despliega.
- No se cambia el shell de login.
- La identidad de Git y los archivos privados van en `~/.gitconfig.local`,
  `~/.config/zsh/local.zsh` o `~/.bashrc.local`, nunca en el repositorio.

## Bash, Zsh y Git

- Bash carga preferencias personales, integraciones condicionales y
  `.config/bash/pacman.sh` si existe.
- Zsh es el shell interactivo modular; `.zshenv` no ejecuta `compinit` y las
  integraciones opcionales se activan sólo si existen.
- Git lee `home/.gitconfig` más `~/.gitconfig.local` y el `include` opcional de
  delta. El helper de credenciales usa `gh` si está disponible.

## Actualizaciones

```bash
sudo pacman -Syu
./scripts/verify.sh
```

El repositorio no actualiza el sistema automáticamente. `./install` consulta
faltantes y puede pedir confirmación para ejecutar `pacman -Syu` y luego
instalar solo los faltantes con Pacman; `scripts/install-packages.sh` conserva
el flujo manual de instalación de paquetes. Ninguno usa AUR ni `--noconfirm`.
