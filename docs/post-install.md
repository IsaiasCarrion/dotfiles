# Arch Linux: post-instalación

Reglas obligatorias: [`../AGENTS.md`](../AGENTS.md). Mapa técnico:
[architecture.md](architecture.md). Reinstalación completa:
[reinstall.md](reinstall.md).

Este documento cubre tareas manuales posteriores a una instalación base de
Arch Linux. `./install` resuelve paquetes faltantes, respaldo de conflictos,
preparación local, enlaces Stow y validación; no administra el escritorio ni
los servicios del sistema.

## Actualizaciones

```bash
sudo pacman -Syu
```

No se ejecutan actualizaciones automáticas ni reinicios desde el repositorio.
Si `pacman` falla por una base de datos vieja durante el bootstrap, actualizar
primero y reintentar.

## Firmware (fwupd, opcional)

```bash
sudo pacman -S fwupd
fwupdmgr --version
sudo fwupdmgr refresh --force
sudo fwupdmgr get-updates
sudo fwupdmgr update
```

Las actualizaciones de firmware pueden requerir reinicio y no se aplican
automáticamente.

## Drivers NVIDIA

Si el equipo tiene GPU NVIDIA, instalar los paquetes adecuados para el kernel
en uso y verificar el módulo:

```bash
lspci -k | grep -A3 -iE 'vga|3d'
nvidia-smi
./scripts/diagnose-system.sh
```

No se instalan drivers desde el repositorio.

## Docker (opcional)

Si se usa Docker:

```bash
sudo pacman -S docker
sudo systemctl enable --now docker
```

El repositorio no habilita ni modifica servicios. Podman también está
disponible como paquete opcional en `packages/optional.txt`.

## Bluetooth

```bash
sudo pacman -S bluez bluez-utils
sudo systemctl enable --now bluetooth
```

## Shell y Ghostty

- El shell de login se configura fuera de este repositorio.
- Ghostty usa `.config/ghostty/config.ghostty` y un tema local
  `~/.config/ghostty/themes/dankcolors`; si falta, el despliegue instala el
  respaldo versionado `assets/ghostty/dankcolors` sin sobrescribir uno existente.
- Verificar con `ghostty +validate-config`.

## GitHub CLI

```bash
gh auth login
gh auth status
```

El helper de credenciales de Git usa `gh` cuando está instalado y autenticado.

## Verificación final

```bash
cd ~/dotfiles
./scripts/test.sh
./scripts/verify.sh --repo
./scripts/verify.sh
```

Revisar también el informe de `./scripts/diagnose-system.sh` y confirmar que
los archivos privados (`~/.gitconfig.local`, `~/.config/zsh/local.zsh`,
`~/.config/opencode/service.json`) siguen fuera del repositorio.
