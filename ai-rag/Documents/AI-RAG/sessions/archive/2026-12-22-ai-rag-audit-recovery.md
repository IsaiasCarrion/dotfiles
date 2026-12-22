---
id: session-2026-12-22-001
title: "Auditoría, recuperación e implementación del espacio de trabajo AI-RAG"
type: session
status: VERIFIED
created: 2026-12-22
updated: 2026-12-22
project: ai-rag
tags:
  - ai-rag
  - recuperacion
  - stow
  - documentacion
tools:
  - opencode
  - terminal
source:
  - path: ../../research/ai-rag-workspace-audit-recovery.md
related:
  - ../../INDEX.md
  - ../../AGENTS.md
  - ../../CONVENTIONS.md
confidence: high
---

# Auditoría, recuperación e implementación del espacio de trabajo AI-RAG

## Identificación

- **ID de sesión:** `session-2026-12-22-001`
- **Fecha:** 2026-12-22 (zona horaria `-03`)
- **Proyecto:** `ai-rag`
- **Agente / herramienta:** OpenCode (`opencode`) con terminal
- **Objetivo:** Auditar el espacio de trabajo AI-RAG existente, reparar rutas y symlinks rotos de Stow, preservar información válida, implementar el flujo de metadatos/sesiones/agentes y validar el resultado.

## Estado inicial

- **Entorno:** estación de trabajo Linux (`~` = `/home/xizzy`), GNU Stow `/usr/bin/stow`, Python 3.14.10, PyYAML disponible, repositorio Git en `~/dotfiles` en la rama `master`.
- **Espacio de trabajo:** `~/Documents/AI-RAG` (directorio real, no un symlink).
- **Paquete de Stow:** `ai-rag`; fuente `~/dotfiles/ai-rag/Documents/AI-RAG/`; destino `~/`; `~/dotfiles/.stowrc` contenía `--no-folding`.
- **Condiciones de partida:**
  - `cat INDEX.md` fallaba con `No such file or directory`.
  - El destino contenía 23 symlinks rotos y 5 copias regulares (`CONVENTIONS.md`, `handoff/README.md`, `knowledge/README.md`, `projects/README.md`, `runbooks/README.md`) que no eran enlaces de Stow.
  - La fuente contenía 23 symlinks con destinos relativos como `../../dotfiles/ai-rag/Documents/AI-RAG/AGENTS.md`; estos resolvían de vuelta a la misma ruta y hacían bucle.
  - `git status --porcelain` en `~/dotfiles` mostraba ` M bash/.bashrc` preexistente; no se tocó.
  - Los documentos raíz existentes eran en su mayoría archivos de andamiaje de relleno; `CONVENTIONS.md` contenía un esquema parcial sin ID únicos ni flujo de sesiones.

## Trabajo realizado

### Acciones

1. Inspeccioné el destino, la fuente, los destinos de symlinks, contenidos de archivos, permisos, historial de Git y la configuración existente de OpenCode/Hermes.
2. Identifiqué el commit `3f9ea9e` (`fix: fix .md AI-RAG`) como el cambio que reemplazó archivos regulares en la fuente por symlinks e introdujo las 5 copias nuevas independientes.
3. Creé una copia de seguridad con marca de tiempo antes de modificar.
4. Restauré los 23 symlinks de la fuente como archivos regulares desde la última revisión válida `da02c90`.
5. Verifiqué que las 5 copias del destino fueran idénticas byte a byte a la fuente, eliminé las copias (con respaldo) y volví a aplicar Stow.
6. Implementé los documentos de gobernanza actualizados, plantillas, guías de agentes, script de validación, README de navegación, registro de sesión e informe.
7. Ejecuté Stow y las comprobaciones de validación.

### Comandos ejecutados

Copia de seguridad:

```bash
BK="$HOME/backups/ai-rag-20261222-011113"
mkdir -p "$BK"
cp -a "$HOME/Documents/AI-RAG" "$BK/target-AI-RAG"
cp -a "$HOME/dotfiles/ai-rag/Documents/AI-RAG" "$BK/source-AI-RAG"
(cd "$HOME/dotfiles" && git status --porcelain > "$BK/git-status.txt" && git log --oneline -5 > "$BK/git-log.txt" && git diff -- bash/.bashrc > "$BK/existing-bash.patch" || true)
```

**Resultado:** copia creada en `~/backups/ai-rag-20261222-011113/` (244K).

Restaurar archivos fuente desde Git:

```bash
set -e
cd "$HOME/dotfiles"
n=0
while IFS= read -r -d '' link; do
  rel="${link#ai-rag/Documents/AI-RAG/}"
  tmp=$(mktemp)
  git show "da02c90:ai-rag/Documents/AI-RAG/$rel" > "$tmp"
  rm -- "$link"
  mv "$tmp" "$link"
  chmod 644 "$link"
  n=$((n+1))
done < <(find ai-rag/Documents/AI-RAG -type l -print0)
echo "Restored $n symlinks to regular files"
```

**Resultado:** `Restored 23 symlinks to regular files`; no quedaron enlaces en la fuente.

Eliminar copias independientes y aplicar Stow:

```bash
SRC="$HOME/dotfiles/ai-rag/Documents/AI-RAG"
TGT="$HOME/Documents/AI-RAG"
for f in CONVENTIONS.md handoff/README.md knowledge/README.md projects/README.md runbooks/README.md; do
  cmp -s "$TGT/$f" "$SRC/$f" || { echo "DIFF refusing $f"; exit 1; }
  rm -- "$TGT/$f"
done
cd ~ && stow -v -d "$HOME/dotfiles" -t "$HOME" ai-rag
```

**Resultado:** Stow creó 5 enlaces (`CONVENTIONS.md`, `handoff/README.md`, `knowledge/README.md`, `projects/README.md`, `runbooks/README.md`). Los seis archivos raíz eran legibles.

Stow final tras agregar nuevos directorios (ejecutado desde el repositorio de dotfiles para que aplique `.stowrc` `--no-folding`):

```bash
cd "$HOME/dotfiles" && stow -v ai-rag
```

**Resultado:** creó directorios reales en el destino `agents/`, `scripts/` y `templates/` con symlinks por archivo. Una ejecución anterior desde `~` había plegado esos nuevos directorios en symlinks de directorio; los tres symlinks de directorio del destino se eliminaron y se recrearon con esta ejecución.

Validación:

```bash
python3 ~/Documents/AI-RAG/scripts/validate.py
```

**Resultado:** `PASS: all checks succeeded` (43 archivos Markdown verificados, 4 ID de documento verificados, 769 comprobaciones ejecutadas).

### Archivos creados o modificados

Todas las rutas siguientes son relativas a la fuente de Stow `~/dotfiles/ai-rag/Documents/AI-RAG/` y aparecen en el destino como symlinks de Stow.

| Ruta | Cambio |
| --- | --- |
| `AGENTS.md`, `INDEX.md`, `CONTEXT.md`, `RULES.md`, `CONVENTIONS.md`, `CHANGELOG.md` | Contenido de gobernanza y punto de entrada actualizado |
| 23 rutas de symlinks corruptos en la fuente | Convertidas de nuevo a archivos Markdown regulares; 18 rutas README/TO-REVIEW y 5 documentos raíz actualizados; `CONVENTIONS.md` (ya era regular) actualizado por separado |
| `templates/README.md`, `templates/session.md`, `templates/decision.md`, `templates/knowledge.md`, `templates/research.md`, `templates/runbook.md`, `templates/project.md` | Creados |
| `agents/README.md`, `agents/opencode.md`, `agents/hermes.md` | Creados |
| `scripts/README.md`, `scripts/validate.py` | Creados |
| `research/README.md`, `research/ai-rag-workspace-audit-recovery.md` | Creados |
| `sessions/README.md`, `sessions/archive/2026-12-22-ai-rag-audit-recovery.md` | Creados |
| `research/pending/README.md`, `research/validated/README.md` | Contenido de navegación actualizado |

### Servicios y configuración afectados

- No se cambiaron servicios.
- No se modificó la configuración global de OpenCode, Hermes ni Bash.
- La modificación preexistente de `bash/.bashrc` en `~/dotfiles` se preservó sin tocar.
- El repositorio de dotfiles no se preparó ni se confirmó con commit.

## Resultados

### Operaciones exitosas

- Copia de seguridad previa a las modificaciones completada.
- 23 archivos fuente recuperados desde la revisión Git `da02c90`.
- 5 archivos independientes del destino reemplazados por enlaces de Stow.
- Estructura del espacio de trabajo, esquema de metadatos, plantillas, registro de sesión, informes y validador creados.
- `INDEX.md` y archivos raíz leídos correctamente a través de la ruta de destino.

### Operaciones fallidas

- Ninguna que requiriera recuperación más allá de los hallazgos iniciales de la auditoría.

### Pruebas y validación

| Verificación | Comando | Resultado |
| --- | --- | --- |
| Legibilidad de archivos raíz | `cat` de documentos raíz por rutas del destino | PASS — los seis archivos raíz legibles |
| Simulación de Stow antes de reparar | `cd ~ && stow -n -v -d "$HOME/dotfiles" -t "$HOME" ai-rag` | Reportó exactamente los 5 conflictos conocidos |
| Stow tras reparar | `cd ~ && stow -v -d "$HOME/dotfiles" -t "$HOME" ai-rag` | PASS — 5 enlaces creados, sin conflictos |
| Stow final desde repositorio dotfiles | `cd "$HOME/dotfiles" && stow -v ai-rag` | PASS — directorios reales con enlaces por archivo; aplicó `.stowrc` `--no-folding` |
| Validación completa | `python3 ~/Documents/AI-RAG/scripts/validate.py` | PASS — 43 archivos Markdown, 4 ID, 769 comprobaciones |

### Evidencia de verificación

La salida final del validador y el árbol detallado están registrados en [research/ai-rag-workspace-audit-recovery.md](../../research/ai-rag-workspace-audit-recovery.md). Se ejecutó después de escribir todos los archivos del espacio de trabajo y aplicar los enlaces de Stow.

## Decisiones

| Decisión | Justificación | Alternativas consideradas |
| --- | --- | --- |
| Restaurar contenido fuente desde la revisión Git `da02c90` | Es el último estado confirmado con archivos regulares en lugar de symlinks rotos | Reconstruir contenido desde plantillas (rechazado: descartaría contenido válido existente); dejar symlinks (rechazado: bucles autorreferenciales) |
| Mantener la fuente de Stow `~/dotfiles/ai-rag/Documents/AI-RAG/` como canónica | Convención existente de Stow y requisito del usuario; los enlaces del destino resuelven allí | Editar directamente el destino (rechazado: rompe la fuente de verdad) |
| Mantener archivos raíz de gobernanza y README exentos de frontmatter | Convención existente; evita metadatos en archivos estables de navegación/gobernanza mientras los documentos técnicos llevan esquema completo | Agregar frontmatter en todas partes (rechazado: choca con la convención existente y agrega ruido) |
| Agregar `templates/`, `agents/`, `scripts/` solo con necesidades concretas | Plantillas canónicas, configuración por agente separada de la capa común y validación reproducible | Poner todo el contenido en directorios existentes (mezclaría responsabilidades) |
| No modificar la configuración global de Hermes/OpenCode | El usuario pidió inspeccionar primero y separar la configuración de agentes; ambos pueden cargar el `AGENTS.md` del espacio de trabajo desde el directorio de trabajo | Editar `~/.hermes/config.yaml` o `~/.config/opencode/*` (rechazado: innecesario y fuera de la fuente de verdad) |

## Problemas

| Problema | Causa raíz | Solución o estado |
| --- | --- | --- |
| `cat INDEX.md` fallaba | El commit `3f9ea9e` reemplazó archivos regulares de la fuente por symlinks relativos cuyos destinos volvían a la misma ruta | Archivos fuente restaurados desde `da02c90`; todos los symlinks del destino resuelven ahora |
| 5 archivos eran copias regulares en el destino, no enlaces de Stow | Se agregaron a la fuente después de crear los enlaces de Stow o se copiaron aparte | Copias idénticas eliminadas tras respaldo y Stow ejecutado |
| El antiguo `INDEX.md` usaba wikilinks sin resolver y rutas de relleno | El andamiaje inicial nunca se validó | Reescrito con enlaces Markdown relativos a documentos reales |
| El `CONVENTIONS.md` parcial no tenía ID, requisitos de sesión ni integración de agentes | El esquema estaba incompleto | Reescrito con esquema canónico, plantillas y flujo de trabajo |

## Estado final

- **Estado actual:** El espacio de trabajo es legible y está gestionado por Stow desde la fuente de dotfiles. Están presentes todos los archivos obligatorios, plantillas, guías de agentes, herramientas de validación, registro de sesión e informe.
- **Funcionando:** Lectura de archivos raíz a través de `~/Documents/AI-RAG`; enlaces de Stow para todos los archivos fuente; recuperación determinista y script de validación.
- **No funcionando / no resuelto:** Nada conocido en la estructura del espacio de trabajo. Todavía no existe contenido de proyectos, arquitectura ni runbooks porque no se ha verificado y registrado ninguno.
- **Tareas pendientes:** Confirmar los cambios de dotfiles cuando el usuario lo decida (no se hizo en esta sesión); agregar documentos reales de proyecto/arquitectura/runbook a medida que ocurra trabajo; mantener la sincronización con Obsidian manual y revisada.

## Suposiciones

- El contenido de `da02c90` es el contenido más reciente previsto para los archivos reemplazados por symlinks en `3f9ea9e`, porque el commit corrupto no contenía contenido Markdown de reemplazo para esos archivos.
- La modificación preexistente de `bash/.bashrc` pertenece a trabajo del usuario no relacionado y debe permanecer intacta.

## Handoff

- **Próximos pasos recomendados:**
  1. Revisar `git diff` en `~/dotfiles` y confirmar solo los archivos `ai-rag` previstos cuando esté listo.
  2. Usar [templates/session.md](../../templates/session.md) para la próxima tarea significativa.
  3. Agregar documentos verificados de arquitectura, proyecto y runbooks a medida que se complete trabajo real.
  4. Ejecutar `python3 ~/Documents/AI-RAG/scripts/validate.py` tras cambios estructurales.
- **Archivos relevantes:** [INDEX.md](../../INDEX.md), [AGENTS.md](../../AGENTS.md), [CONVENTIONS.md](../../CONVENTIONS.md), [research/ai-rag-workspace-audit-recovery.md](../../research/ai-rag-workspace-audit-recovery.md), [scripts/validate.py](../../scripts/validate.py).
- **Dependencias:** GNU Stow, Python 3 con PyYAML, `rg` para búsqueda.
- **Información necesaria para continuar:** Convención existente: editar la fuente de Stow y ejecutar Stow; nunca usar `stow --adopt` ni `git add .`. La copia de seguridad está en `~/backups/ai-rag-20261222-011113/`.

## Fuentes

- Instantáneas previas a la reparación en `~/backups/ai-rag-20261222-011113/`.
- `git log --oneline --all` y `git show 3f9ea9e` / `git show da02c90` en `~/dotfiles`.
- Inspección del sistema de archivos y comandos de validación registrados en esta sesión.
