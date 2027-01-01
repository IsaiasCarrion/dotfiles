# AGENTS.md — reglas para trabajar en `~/dotfiles`

Este archivo define reglas operativas obligatorias para cualquier agente,
humano o automatizado, sin depender de proveedor, modelo o interfaz. El mapa
técnico vigente, inventario detallado y procedimientos están en
[`docs/architecture.md`](docs/architecture.md); la entrada rápida en
[`README.md`](README.md) y el estado en [`docs/inventory.md`](docs/inventory.md).

## Trabajo multiagente

- Leer este archivo, `docs/architecture.md` y el estado Git antes de actuar;
  inspeccionar el estado real en lugar de asumir informes previos.
- Delimitar el alcance de cada cambio y no sobrescribir, revertir ni atribuir
  cambios ajenos. Si dos tareas se cruzan, coordinar mediante archivos del
  repositorio y detenerse ante conflictos no resueltos.
- Hacer cambios pequeños y verificables; documentar decisiones, pruebas y
  pendientes para que otro agente pueda continuar sin contexto oculto.
- No ejecutar acciones destructivas, de sistema, de red o de Git prohibidas en
  estas reglas aunque otro agente las haya sugerido; pedir autorización.
- Las pruebas son offline y usan `$HOME` temporales. Si falta una herramienta,
  informar `NOT TESTED`; nunca descargar ni compilar dependencias en pruebas.

## Reglas obligatorias

1. **Alcance:** trabajar solo en `~/dotfiles` salvo autorización explícita.
   No tocar `~/.config/opencode/` (salvo los archivos versionados que se
   despliegan con Stow), `~/.opencode/`, `~/.config/gh/`, `~/.hermes/`, Niri,
   el entorno gráfico y sus archivos generados, GNOME, greetd, la configuración
   activa de Ghostty, los atajos, AI-RAG ni el shell predeterminado.
2. **Inspección previa:** leer los archivos y el estado Git antes de modificar;
   preservar cambios preexistentes y no atribuirlos a la tarea actual.
3. **Backup:** antes de editar o eliminar, respaldar en
   `~/.dotfiles-backup/<timestamp>-<motivo>/` (permisos `700`) los archivos
   afectados, generar `manifest.sha256` y verificarlo con `sha256sum -c`. No
   actualizar `LATEST` hasta verificar.
4. **Datos sensibles:** nunca copiar, imprimir ni versionar secretos, tokens,
   claves, credenciales, sesiones, `service.json`, `auth.json`, logs o estado
   runtime. Usar nombres/rutas/permisos como metadatos. Configurar secretos con
   `{env:...}` o `{file:...}`.
5. **Sin cambios de sistema:** no instalar, actualizar ni desinstalar paquetes,
   ni usar `sudo`, sin autorización explícita. El instalador integral `./install`
   es la vía prevista para preparar el entorno: simula con `--dry-run`, instala
   faltantes con Pacman, no usa AUR ni `--noconfirm`, pide confirmación antes de
   `pacman -Syu` y no continúa al despliegue si la instalación falla. No cambiar
   shell ni desplegar o modificar symlinks reales sin autorización explícita.
6. **Stow:** un solo mecanismo con dos targets: `home/` → `$HOME` y `.config/`
   → `$HOME/.config` (nunca `$HOME`). Mantener `--no-folding`, simular con
   `stow -n` y nunca usar `stow --adopt`. El script de despliegue simula por
   defecto; solo `--apply` modifica el sistema. `hypr/` es opcional y requiere
   `--with-hypr`; `git/delta.gitconfig` se omite si `delta` no existe.
7. **Git:** no ejecutar `git add`, `commit`, `push`, `fetch`, `reset`, `clean`,
   `git rm` ni reescribir historial sin autorización explícita. No publicar ni
   forzar pushes ni modificar remotos externos. Usar `git diff --check` y
   conservar el estado inicial. El saneamiento local de credenciales revocadas
   se realiza con `git-filter-repo` y reemplazo seguro; nunca con
   `filter-branch` ni creando bundles, mirrors o copias de la historia
   comprometida.
8. **Eliminaciones:** no borrar archivos o directorios sin autorización
   explícita. Si se autoriza un retiro, hacer backup y usar borrado normal, no
   `git rm`. La auditoría histórica ya fue retirada; no recrear documentos
   históricos sin pedido explícito.
9. **Documentación:** mantener la jerarquía `AGENTS.md` → reglas,
   `docs/architecture.md` → mapa técnico vigente, `README.md` → entrada,
   `docs/inventory.md` → estado, y documentos específicos por componente.
   Contrastar afirmaciones con el sistema/repositorio real. Antes de editar
   documentación, cargar y aplicar el skill
   [`.agents/skills/documentacion-tecnica-es/SKILL.md`](.agents/skills/documentacion-tecnica-es/SKILL.md).
10. **Bash/Zsh:** Zsh es el shell interactivo modular sin frameworks;
    `.zshenv`/`.zprofile` no cargan módulos interactivos. No duplicar
    `compinit`, prompt, plugins ni hooks. Cargar integraciones solo si existe el
    binario o archivo y mantener `zsh-syntax-highlighting` al final. Archivos
    privados van en `~/.config/zsh/local.zsh` (ignorado), nunca versionados.
11. **Starship/Zoxide/plugins:** no inicializar dos veces Starship ni Zoxide.
    Validar Starship sin abrir editor con
    `VISUAL=cat EDITOR=cat timeout 10 starship config` y usar `TERM=xterm` para
    `explain`/`prompt`. Mantener el fallback nativo si falta el binario. Zoxide
    escribe su base en `$XDG_DATA_HOME`; no versionarla. fzf solo se carga con
    TTY; no agregar frameworks Zsh.
12. **OpenCode/Niri/AI-RAG:** OpenCode usa solo los cuatro archivos
    versionados de `.config/opencode/`; `dcp.jsonc` no está activo sin plugin.
    El paquete legado `opencode/` no se despliega ni modifica. Niri, greetd y
    el entorno gráfico, junto con sus archivos generados, quedan fuera de Stow;
    no editar temas generados. `~/Documents/AI-RAG/` es independiente y no se
    incorpora automáticamente.
13. **Validación:** antes de cerrar cambios ejecutar `zsh -n` sobre archivos Zsh,
    `bash -n` sobre scripts y archivos Bash, `git diff --check`,
    `./install --dry-run`, `./scripts/test.sh` y `./scripts/verify.sh --repo`.
    Las pruebas deben ser offline y no descargar ni compilar herramientas; si
    falta una herramienta, registrar `NOT TESTED`. Si algo no puede
    completarse, informar **PARTIAL**; nunca declarar verificado lo solo
    documentado.

## Comandos de referencia

```bash
cd ~/dotfiles
zsh -n .config/zsh/config/*.zsh .config/zsh/aliases/*.zsh \
  .config/zsh/functions/* .config/zsh/integrations/tools.zsh
bash -n bootstrap.sh install scripts/*.sh home/.bashrc home/.bash_profile \
  .config/bash/pacman.sh
git diff --check
./install --dry-run
./scripts/test.sh
./scripts/verify.sh --repo
```

No ejecutar `./install`, `scripts/bootstrap.sh`, `scripts/install-packages.sh`,
`scripts/deploy-dotfiles.sh --apply` ni los instaladores opcionales sobre el
sistema real sin autorización, confirmación y revisión de conflictos.
`./install --dry-run` y `scripts/verify.sh --repo` no modifican el sistema;
`verify.sh --repo` no valida enlaces reales ni aplicaciones instaladas.
