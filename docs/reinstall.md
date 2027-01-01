# Reinstalación limpia en Arch Linux

Reglas obligatorias: [`../AGENTS.md`](../AGENTS.md). Mapa técnico:
[architecture.md](architecture.md). Portabilidad:
[portabilidad.md](portabilidad.md).

Procedimiento para restaurar las configuraciones personales en un sistema Arch
Linux o CachyOS recién instalado sin duplicar lo que administra el sistema.

## 1. Sistema base

1. Instalar Arch Linux (o CachyOS) con un entorno gráfico funcional.
2. Iniciar sesión con un usuario normal con `sudo` disponible.
3. Confirmar conectividad y actualizar el sistema:

   ```bash
   sudo pacman -Syu
   ```

4. Instalar `git` y `stow` si no están:

   ```bash
   sudo pacman -S git stow
   ```

No es necesario respaldar temas, escritorios ni configuraciones generadas: se
regeneran fuera del repositorio. El respaldo del tema de Ghostty viaja en
`assets/ghostty/dankcolors`. Sí hay que conservar los archivos privados que no
se versionan.

## 2. Clonar el repositorio

```bash
git clone <url-del-repositorio> ~/dotfiles
cd ~/dotfiles
```

No ejecutar todavía un despliegue real. Primero revisar el estado y la
documentación:

```bash
git status --short
./scripts/test.sh
./scripts/verify.sh --repo
```

## 3. Paquetes y despliegue integral

```bash
./install --dry-run
./install
```

`./install` detecta Arch/CachyOS, calcula faltantes, explica que `pacman -Syu`
actualiza el sistema completo y pide confirmación antes de actualizarlo; luego
instala solo faltantes con Pacman sin `--noconfirm`, respalda conflictos,
prepara directorios locales y despliega Stow. Si se prefiere, puede revisarse
`./scripts/install-packages.sh --dry-run` antes; el instalador integral no usa
AUR. Revisar la salida antes de confirmar y no instalar paquetes no deseados.

## 4. Restaurar archivos privados

Antes de desplegar, recuperar desde el backup o desde el equipo anterior:

- `~/.gitconfig.local`: identidad y ajustes privados de Git.
- `~/.config/zsh/local.zsh`: alias o variables privadas de Zsh.
- `~/.bashrc.local`: preferencias privadas de Bash.
- Runtime de OpenCode: `~/.config/opencode/service.json`, `auth.json`,
  sesiones y caché, siempre fuera del repositorio.
- Tema activo local de Ghostty en `~/.config/ghostty/themes/dankcolors`, si se
  quiere conservar una personalización generada. Si falta, el despliegue copia
  el respaldo versionado `assets/ghostty/dankcolors`.

No copiar secretos dentro de `~/dotfiles`.

## 5. Desplegar con Stow

El despliegue ya forma parte de `./install`. Para revisar o repetir solo Stow:

```bash
cd ~/dotfiles
./scripts/deploy-dotfiles.sh            # simulación: revisar conflictos
./scripts/deploy-dotfiles.sh --apply --yes
```

Si se desea el módulo opcional de Hyprland:

```bash
./install --with-hypr
# o bien:
./scripts/deploy-dotfiles.sh --apply --yes --with-hypr
```

Los conflictos se respaldan en `~/.dotfiles-backup/<timestamp>/`. No usar
`stow --adopt`.

## 6. Verificar

```bash
cd ~/dotfiles
zsh -n .config/zsh/config/*.zsh .config/zsh/aliases/*.zsh \
  .config/zsh/functions/* .config/zsh/integrations/tools.zsh
bash -n bootstrap.sh install scripts/*.sh home/.bashrc home/.bash_profile \
  .config/bash/pacman.sh
git diff --check
./scripts/test.sh
./scripts/verify.sh --repo
./scripts/verify.sh
```

## 7. Tareas posteriores

- Configurar el shell de login si se desea Zsh (fuera del repositorio).
- Autenticar GitHub CLI con `gh auth login`.
- Revisar `./scripts/diagnose-system.sh`.
- Configurar el escritorio, temas y atajos fuera del repositorio.

## Lista de comprobación

- [ ] Sistema actualizado y `stow` instalado.
- [ ] Repositorio en `~/dotfiles` sin secretos.
- [ ] Paquetes faltantes instalados explícitamente.
- [ ] Archivos privados restaurados fuera del repositorio.
- [ ] Simulación Stow revisada sin conflictos inesperados.
- [ ] Despliegue aplicado con `--apply`.
- [ ] `./scripts/test.sh` y `./scripts/verify.sh` ejecutados.
- [ ] Ghostty valida su configuración con `ghostty +validate-config`.
- [ ] Historial local de Git revisado; el saneamiento local no alcanza remotos,
      forks ni clones externos.
