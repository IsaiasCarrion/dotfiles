---
id: research-ai-rag-workspace-audit-recovery
title: "Informe de auditoría, recuperación e implementación del espacio de trabajo AI-RAG"
type: research
status: VERIFIED
created: 2026-12-22
updated: 2026-12-22
project: ai-rag
tags:
  - ai-rag
  - auditoria
  - recuperacion
  - implementacion
tools:
  - opencode
  - terminal
source:
  - path: ../scripts/validate.py
related:
  - ../INDEX.md
  - ../AGENTS.md
  - ../CONVENTIONS.md
  - ../sessions/archive/2026-12-22-ai-rag-audit-recovery.md
confidence: high
---

# Informe de auditoría, recuperación e implementación del espacio de trabajo AI-RAG

## Resumen ejecutivo

La falla del espacio de trabajo fue causada por el commit `3f9ea9e` en `~/dotfiles`, que reemplazó 23 archivos Markdown regulares en la fuente de Stow por symlinks que apuntaban de vuelta a las mismas rutas de la fuente. Stow propagó esos symlinks al destino, dejando los archivos raíz ilegibles. Además, 5 archivos del destino eran copias regulares independientes en lugar de enlaces de Stow.

Los 23 archivos fuente se recuperaron de la última revisión válida `da02c90`, las 5 copias se verificaron idénticas y se reemplazaron por enlaces de Stow, y el espacio de trabajo se completó con un esquema de metadatos, plantillas, flujo de sesiones, guías de integración de agentes, herramientas de validación y este informe. No se eliminó información existente; primero se tomaron copias de seguridad completas. No se modificó ninguna configuración global de agentes, shell ni servicios.

Un detalle de Stow se corrigió durante la implementación: invocar Stow desde `~` no leyó `~/dotfiles/.stowrc` (`--no-folding`) y plegó los nuevos directorios `agents/`, `scripts/` y `templates/` en symlinks de directorio. Esos tres enlaces de destino se eliminaron y se volvió a ejecutar Stow desde `~/dotfiles` (`cd ~/dotfiles && stow ai-rag`), produciendo directorios reales en el destino con symlinks por archivo, como se requiere.

## 1. Problemas originales descubiertos

1. `~/Documents/AI-RAG/INDEX.md` (y los demás archivos raíz) no se podían leer porque las entradas del destino eran symlinks a entradas de la fuente que a su vez eran los mismos symlinks relativos.
2. 23 archivos fuente tenían modo `120000` (symlink) en Git en lugar de contenido regular.
3. 5 archivos del destino (`CONVENTIONS.md`, `handoff/README.md`, `knowledge/README.md`, `projects/README.md`, `runbooks/README.md`) eran archivos regulares copiados independientemente de Stow.
4. `INDEX.md` usaba wikilinks de Obsidian y enlaces a rutas inexistentes (`architecture/infrastructure`, etc.).
5. El `CONVENTIONS.md` existente tenía un esquema parcial de frontmatter sin ID únicos, `tools`, formato de lista en `source` ni requisitos específicos de sesión.
6. No existían plantilla de sesión, registro de sesión, guía de integración específica por agente ni script de validación.
7. Varios README de directorio eran marcadores vacíos (`Directorio reservado para contenido futuro.`).

## 2. Causas raíz

- El commit `3f9ea9e` (`fix: fix .md AI-RAG`) cambió archivos regulares de la fuente por symlinks relativos con destinos como `../../dotfiles/ai-rag/Documents/AI-RAG/AGENTS.md`. Resueltos desde el directorio fuente, esas rutas apuntan de vuelta a los mismos archivos. El commit no tenía contenido Markdown de reemplazo para los archivos afectados.
- Los 5 archivos regulares más nuevos estaban presentes en fuente y destino con contenido idéntico, lo que indica que se agregaron fuera de los enlaces de Stow existentes.
- El andamiaje original nunca se validó en cuanto a symlinks, enlaces, metadatos ni flujo de sesiones.

## 3. Ubicación de la copia de seguridad

`~/backups/ai-rag-20261222-011113/`

Contenido:

- `target-AI-RAG/` — copia previa a la reparación de `~/Documents/AI-RAG` (conservando symlinks)
- `source-AI-RAG/` — copia previa a la reparación de `~/dotfiles/ai-rag/Documents/AI-RAG/`
- `git-status.txt`, `git-log.txt`, `existing-bash.patch` — estado previo de dotfiles, incluida la modificación de `bash/.bashrc` que no se tocó

## 4. Árbol final de directorios

```text
AI-RAG/
├── AGENTS.md
├── CHANGELOG.md
├── CONTEXT.md
├── CONVENTIONS.md
├── INDEX.md
├── RULES.md
├── agents/
│   ├── README.md
│   ├── hermes.md
│   └── opencode.md
├── architecture/
│   └── README.md
├── decisions/
│   └── README.md
├── drafts/
│   └── README.md
├── handoff/
│   ├── README.md
│   ├── TO-REVIEW.md
│   └── approved/
│       └── README.md
├── knowledge/
│   ├── README.md
│   ├── concepts/README.md
│   ├── references/README.md
│   └── technical/README.md
├── projects/
│   ├── README.md
│   ├── career/README.md
│   ├── development/README.md
│   └── homelab/README.md
├── research/
│   ├── README.md
│   ├── ai-rag-workspace-audit-recovery.md
│   ├── pending/README.md
│   └── validated/README.md
├── runbooks/
│   ├── README.md
│   ├── deployment/README.md
│   ├── maintenance/README.md
│   └── troubleshooting/README.md
├── scripts/
│   ├── README.md
│   └── validate.py
├── sessions/
│   ├── README.md
│   ├── active/README.md
│   └── archive/
│       ├── README.md
│       ├── 2026-12-22-ai-rag-audit-recovery.md
│       └── 2026-12-22-spanish-translation.md
└── templates/
    ├── README.md
    ├── decision.md
    ├── knowledge.md
    ├── project.md
    ├── research.md
    ├── runbook.md
    └── session.md
```

En el destino `~/Documents/AI-RAG`, cada archivo anterior es un symlink relativo de Stow al archivo correspondiente en `~/dotfiles/ai-rag/Documents/AI-RAG/`; los directorios son reales porque Stow usa `--no-folding`.

## 5. Archivos creados

- `templates/README.md`, `templates/session.md`, `templates/decision.md`, `templates/knowledge.md`, `templates/research.md`, `templates/runbook.md`, `templates/project.md`
- `agents/README.md`, `agents/opencode.md`, `agents/hermes.md`
- `scripts/README.md`, `scripts/validate.py`
- `research/README.md`, `research/ai-rag-workspace-audit-recovery.md`
- `sessions/README.md`, `sessions/archive/2026-12-22-ai-rag-audit-recovery.md`, `sessions/archive/2026-12-22-spanish-translation.md`

## 6. Archivos modificados

Todos bajo la fuente de Stow `~/dotfiles/ai-rag/Documents/AI-RAG/`:

- Raíz: `AGENTS.md`, `INDEX.md`, `CONTEXT.md`, `RULES.md`, `CONVENTIONS.md`, `CHANGELOG.md`
- Navegación: `architecture/README.md`, `decisions/README.md`, `drafts/README.md`, `handoff/README.md`, `handoff/TO-REVIEW.md`, `handoff/approved/README.md`, `knowledge/README.md`, `knowledge/concepts/README.md`, `knowledge/technical/README.md`, `knowledge/references/README.md`, `projects/README.md`, `projects/career/README.md`, `projects/development/README.md`, `projects/homelab/README.md`, `research/pending/README.md`, `research/validated/README.md`, `runbooks/README.md`, `runbooks/deployment/README.md`, `runbooks/maintenance/README.md`, `runbooks/troubleshooting/README.md`, `sessions/active/README.md`, `sessions/archive/README.md`

## 7. Symlinks reparados

- 23 entradas de la fuente se restauraron de symlinks a archivos regulares usando `git show da02c90:<ruta>`.
- 23 symlinks existentes del destino ahora resuelven correctamente a esos archivos fuente regulares.
- 5 archivos del destino se eliminaron tras compararlos byte a byte (`cmp -s`) contra la fuente y se recrearon como symlinks de Stow ejecutando `stow -v -d ~/dotfiles -t ~ ai-rag`.
- No se usó `stow --adopt`.

## 8. Esquema de metadatos

El esquema canónico está documentado en [CONVENTIONS.md](../CONVENTIONS.md). Campos obligatorios de frontmatter para documentos técnicos:

`id`, `title`, `type`, `status`, `created`, `updated`, `project`, `tags`, `confidence`.

Campos opcionales: `tools`, `source`, `related`.

- Tipos: `session`, `project`, `decision`, `architecture`, `knowledge`, `research`, `runbook`, `handoff`, `draft`.
- Estados: `VERIFIED`, `ASSUMED`, `PROPOSED`, `PENDING`, `OBSOLETE`.
- Confianza: `high`, `medium`, `low`.
- Fechas: ISO 8601 `YYYY-MM-DD`.
- ID: identificadores únicos en kebab-case minúscula con prefijo de tipo (`session-YYYY-MM-DD-NNN`, `adr-NNNN-titulo-corto`, etc.).
- Enlaces: solo enlaces Markdown relativos; se verifican las rutas de `related` y `source`.
- Exentos de frontmatter: archivos raíz de gobernanza, `README.md` de navegación, `handoff/TO-REVIEW.md` y `templates/`.

## 9. Flujo de documentación de sesiones

1. Crea `sessions/active/YYYY-MM-DD-<tema>.md` a partir de [templates/session.md](../templates/session.md).
2. Registra identificación, estado inicial, acciones, comandos exactos, archivos modificados, servicios/configuración afectados, resultados, pruebas, decisiones, problemas/causas raíz, estado final, suposiciones y handoff.
3. Marca honestamente los hechos ejecutados/probados/verificados; etiqueta sugerencias y suposiciones.
4. Mueve las sesiones completadas a `sessions/archive/` y actualiza los enlaces.
5. Promueve hallazgos reutilizables a conocimiento, decisiones, arquitectura, runbooks o proyectos; enlaza en ambos sentidos.
6. Actualiza `INDEX.md` y agrega candidatos de revisión a `handoff/TO-REVIEW.md` cuando sea necesario.

Registro real de esta sesión: [sessions/archive/2026-12-22-ai-rag-audit-recovery.md](../sessions/archive/2026-12-22-ai-rag-audit-recovery.md).

## 10. Detalles de integración con OpenCode

Ver [agents/opencode.md](../agents/opencode.md). OpenCode usa el espacio de trabajo como directorio de trabajo y carga automáticamente el [AGENTS.md](../AGENTS.md) compartido. No hizo falta ningún plugin de OpenCode ni cambio de configuración global; `~/.config/opencode/` solo se inspeccionó.

## 11. Detalles de integración con Hermes

Ver [agents/hermes.md](../agents/hermes.md). Hermes autoinyecta `AGENTS.md` desde su directorio de trabajo actual, por lo que iniciar Hermes en `~/Documents/AI-RAG` carga las instrucciones compartidas. No se modificó `~/.hermes/config.yaml`, `SOUL.md` ni skills. La configuración permanece separada de la capa Markdown compartida.

## 12. Resultados de validación

Comando de validación:

```bash
python3 ~/Documents/AI-RAG/scripts/validate.py
```

Resultado tras la traducción al español:

```text
Workspace: /home/xizzy/Documents/AI-RAG
Markdown files checked: 44
Document IDs checked: 5
Checks run: 817
PASS: all checks succeeded
```

Comprobaciones adicionales realizadas:

- Los archivos raíz se leyeron correctamente a través de las rutas del destino.
- La simulación de Stow tras la reparación no reportó conflictos.
- `git status` en `~/dotfiles` muestra la modificación preexistente de `bash/.bashrc` más los archivos `ai-rag` modificados/agregados; no se preparó ni confirmó ningún cambio.
- No se introdujeron secretos ni credenciales; el validador escanea patrones comunes de secretos.

## 13. Limitaciones restantes

- Los cambios de dotfiles no están confirmados (commit). Permanecen en el árbol de trabajo para revisión del usuario; `bash/.bashrc` es una modificación preexistente no relacionada y no se tocó.
- Todavía no existe contenido real de proyectos, arquitectura, decisiones o runbooks más allá de los README; deben crearse a medida que ocurra trabajo verificado.
- La sincronización con Obsidian sigue siendo un paso manual de revisión humana (no se agregó integración con un vault de Obsidian).
- El validador verifica estructura, metadatos, enlaces, enlaces de Stow y patrones básicos de secretos, no precisión semántica ni encabezados destino de anclas.
- El frontmatter está intencionalmente exento en archivos raíz de gobernanza y README de navegación según la convención existente.

## 14. Comandos exactos para usar el sistema

Leer el espacio de trabajo:

```bash
cd ~/Documents/AI-RAG
cat INDEX.md
cat AGENTS.md
cat RULES.md
cat CONVENTIONS.md
```

Buscar de forma determinista:

```bash
rg -n "<palabra-clave>" --glob '*.md'
rg -n '^id:|^type:|^status:|^project:' --glob '*.md'
rg --files --glob '*.md'
```

Iniciar agentes en el espacio de trabajo:

```bash
cd ~/Documents/AI-RAG
opencode
# o
hermes
```

Validar después de editar:

```bash
python3 ~/Documents/AI-RAG/scripts/validate.py
```

Aplicar cambios de Stow después de editar la fuente (nunca uses `--adopt`):

```bash
cd ~/Documents/AI-RAG
# editar archivos aquí (resuelven a la fuente de Stow)
cd ~/dotfiles
stow ai-rag
```

Revisar cambios:

```bash
cd ~/dotfiles
git status --porcelain -- ai-rag bash/.bashrc
git diff -- ai-rag
```

Restaurar el estado previo a la reparación si alguna vez es necesario (solo para un reversión intencional; revisa primero la copia):

```bash
ls -la ~/backups/ai-rag-20261222-011113/
```

## Preguntas abiertas

- Ninguna bloqueante. Trabajo futuro: decidir si se agrega un wrapper de skill de Hermes o exportación a un vault de Obsidian; ambos están fuera del alcance actual centrado en Markdown.

## Fuentes

- Estado previo a la reparación en `~/backups/ai-rag-20261222-011113/`.
- `git log` y `git show 3f9ea9e`, `git show da02c90` en `~/dotfiles`.
- Inspección del sistema de archivos y de Stow el 2026-12-22.
- Salida de [scripts/validate.py](../scripts/validate.py) tras la implementación y la traducción.
