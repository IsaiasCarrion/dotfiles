# Convenciones de documentos

Reglas de formato, metadatos y estructura del espacio de trabajo. Las etiquetas de estado están definidas en [RULES.md](RULES.md); el comportamiento de los agentes está en [AGENTS.md](AGENTS.md). Este archivo define cómo se ve un documento y cómo se enlaza.

Aplica a todo documento técnico. Están exentos de frontmatter YAML: los seis documentos raíz de gobernanza (`AGENTS.md`, `INDEX.md`, `CONTEXT.md`, `RULES.md`, `CONVENTIONS.md`, `CHANGELOG.md`), todos los `README.md` de navegación y las plantillas con marcadores bajo `templates/`. Las guías específicas de agentes bajo `agents/` siguen el esquema normal.

## 1. Esquema de frontmatter

Todo documento técnico comienza con frontmatter YAML:

```yaml
---
id: knowledge-integracion-openode
title: "Integración con OpenCode"
type: knowledge
status: VERIFIED
created: 2026-12-22
updated: 2026-12-22
project: ai-rag
tags:
  - opencode
  - integracion-agentes
tools:
  - opencode
source:
  - path: agents/opencode.md
related:
  - ../INDEX.md
  - ../decisions/ADR/ADR-0002-estructura-portable-ai-rag.md
confidence: high
---
```

### Campos obligatorios

| Campo | Contenido |
| --- | --- |
| `id` | Identificador único en minúsculas. Ver formatos de ID abajo. Nunca se reutiliza. |
| `title` | Título legible por humanos, que coincide con el H1. |
| `type` | Uno de: `project`, `decision`, `architecture`, `knowledge`, `research`, `runbook`, `handoff`. |
| `status` | `VERIFIED`, `ASSUMED`, `PROPOSED`, `PENDING` u `OBSOLETE` (ver [RULES.md](RULES.md)). |
| `created` | `YYYY-MM-DD`, fecha de primera creación. Nunca se cambia después. |
| `updated` | `YYYY-MM-DD`, fecha del último cambio sustantivo. |
| `project` | Slug del proyecto en kebab-case minúscula, o `general`. |
| `tags` | Lista de palabras clave cortas en minúsculas; puede quedar vacía solo si de verdad no aplica ninguna. |
| `confidence` | `high`, `medium` o `low`. |

### Campos opcionales

| Campo | Contenido |
| --- | --- |
| `tools` | Lista de herramientas o agentes usados o descritos. |
| `source` | Lista de entradas de procedencia: ruta relativa como string o mapeo con `path` y `note` opcional. |
| `related` | Lista de rutas relativas a documentos relacionados, resueltas desde el directorio del documento. |

No inventes metadatos cuando la información no está disponible. No agregues campos que ninguna herramienta ni lector consuma.

### Formatos de ID

| Tipo | Patrón | Ejemplo |
| --- | --- | --- |
| `decision` | `adr-NNNN-titulo-corto` | `adr-0002-estructura-portable-ai-rag` |
| `project` | `project-titulo-corto` | `project-ai-rag` |
| `architecture` | `architecture-titulo-corto` | `architecture-workspace-ai-rag` |
| `knowledge` | `knowledge-titulo-corto` | `knowledge-runtime-ai-rag` |
| `research` | `research-titulo-corto` | `research-auditoria-ai-rag` |
| `runbook` | `runbook-titulo-corto` | `runbook-operar-sesiones-runtime` |
| `handoff` | `handoff-YYYY-MM-DD-NNN` | `handoff-2026-12-22-001` |

Los ID deben ser únicos en todo el espacio de trabajo. Usa kebab-case minúscula después del prefijo de tipo.

## 2. Nombres de archivo y ubicaciones

- Minúsculas, ASCII, `kebab-case`, `.md`. Sin espacios, acentos ni fechas en nombres de directorios salvo donde se indique.
- Descriptivos y específicos: `pve-backup-job-layout.md`, no `notes2.md`.
- Decisiones: `decisions/ADR/ADR-NNNN-titulo-corto.md` (prefijo `ADR-` en mayúsculas; ID en minúsculas `adr-`).
- Runbooks: `runbooks/<categoría>/<accion>-<objeto>.md`; categorías opcionales `deployment/`, `maintenance/`, `troubleshooting/`.
- Conocimiento: `knowledge/concepts/`, `knowledge/technical/` o `knowledge/references/`; crea solo las categorías con contenido.
- Proyectos: `projects/<categoría>/<proyecto>/` con archivos opcionales `README.md`, `overview.md`, `objectives.md`, `architecture.md`, `components/`, `implementation/`, `operations/`, `issues/`, `references.md`; crea solo los que aporten valor.
- Investigación: directorio `research/active/<nombre>/` con archivos opcionales `README.md`, `sources.md`, `hypotheses.md`, `experiments/`, `evidence/`, `analysis.md`, `conclusion.md`. Al completarse puede pasar a `research/archive/<nombre>/`.
- Handoffs temporales: `handoff/pending/YYYY-MM-DD-<tema>.md`; no se archivan.
- Arquitectura: `architecture/system/`, `architecture/workflows/`, `architecture/standards/`; los estándares canónicos de documentación siguen en estos documentos raíz y no se duplican.
- Un tema por archivo. Si un nombre de archivo necesita "y", probablemente sean dos documentos.

## 3. Fechas y hora

- Fechas: `YYYY-MM-DD`. Marcas de tiempo, cuando se necesiten: `YYYY-MM-DD HH:MM` con la zona horaria indicada.
- Las versiones y hashes se copian literalmente.
- Las afirmaciones de estado actual llevan una fecha `Observado:`.

## 4. Enlaces

- Solo enlaces Markdown relativos, con destinos resueltos desde la ubicación del archivo. No se usan wikilinks (`[[...]]`), para que los enlaces funcionen fuera de Obsidian.
- Incluye la extensión `.md` en enlaces a documentos.
- Enlaza al archivo destino, no a un encabezado, salvo que el encabezado sea estable.
- Todo enlace debe resolver. Un enlace a un archivo inexistente es un defecto, no un marcador de posición.
- Un documento canónico por conocimiento: los documentos derivados enlazan al original.
- Agrega descubribilidad bidireccional: un documento nuevo se enlaza desde el README de su directorio, desde [INDEX.md](INDEX.md) o desde un documento relacionado.

## 5. Estructura

- Exactamente un H1, idéntico a `title`.
- H2 para secciones principales, H3 para subsecciones. No saltes niveles.
- Párrafos cortos, listas para enumeraciones, tablas para comparar opciones o estados.
- Usa los nombres de sección estables de las plantillas.
- Coloca las preguntas abiertas en una sección `## Preguntas abiertas`, no dentro de la prosa.
- Termina los documentos sustantivos con `## Fuentes`.

## 6. Bloques de código y comandos

- Encierra siempre los bloques de código con un lenguaje: `bash`, `yaml`, `ini`, `text`, `json`, `nftables`, `python`.
- Los comandos se escriben sin caracteres de prompt.
- La salida esperada va en un bloque `text` separado etiquetado "Salida esperada", nunca mezclada con el comando.
- Los marcadores usan corchetes angulares: `<host>`, `<interfaz>`, `<api-token>`.
- Sin secretos reales, tokens ni datos personales en bloques de código.
- Marca los comandos destructivos con una advertencia explícita inmediatamente antes del bloque.

## 7. Tipos de documento y plantillas

| Tipo | Plantilla | Responsabilidad |
| --- | --- | --- |
| `decision` | [templates/decision.md](templates/decision.md) | ADR: contexto, problema, alternativas, decisión, justificación y consecuencias |
| `architecture` | [templates/architecture.md](templates/architecture.md) | Estado actual construido de un sistema o flujo |
| `knowledge` | [templates/knowledge.md](templates/knowledge.md) | Explicación reutilizable o referencia permanente de consulta |
| `research` | [templates/research.md](templates/research.md) | Conclusión o nota de una investigación con hipótesis, evidencia y fuentes |
| `runbook` | [templates/runbook.md](templates/runbook.md) | Procedimiento accionable verificado con verificación y reversión |
| `project` | [templates/project.md](templates/project.md) | Intención, alcance, estado y próximos pasos del proyecto |
| `handoff` | [templates/handoff.md](templates/handoff.md) | Transferencia temporal con ocho secciones obligatorias |

Los handoffs temporales usan [templates/handoff.md](templates/handoff.md) con Proyecto, Objetivo, Estado actual, Cambios realizados, Evidencia, Problemas conocidos, Próximas acciones y Archivos relevantes. `scripts/check-docs.py` verifica estas secciones y que no queden marcadores de plantilla.

- Los comandos realmente ejecutados se marcan `Tested: YYYY-MM-DD on <host>`.
- Los comandos no ejecutados se marcan `Sin probar — derivado de <fuente>` y no se describen como procedimiento verificado.
- Nunca presentes salida inventada. Si no se conoce la salida exacta, describe el criterio de éxito.

## 8. Actualización y estado de runtime

- Actualiza `updated:` en cada edición sustantiva. Las correcciones de erratas no cuentan.
- Agrega `## Notas de cambios` solo para decisiones, documentos de arquitectura y runbooks; añade una línea fechada por cada cambio significativo.
- Nunca reescribas afirmaciones históricas aceptadas: supersédelas (ver [RULES.md](RULES.md)).
- Mantén los documentos por debajo de unas 300 líneas.
- Actualiza `INDEX.md` al agregar, mover o quitar un documento descubrible.
- El estado de runtime vive en `~/.local/state/ai-rag/` (`AI_RAG_STATE_DIR` o `--state-dir` para pruebas), fuera del paquete Stow. Cada sesión es un JSON atómico en `sessions/<runtime-id>.json`.
- Los estados de runtime `ACTIVE`, `COMPLETED`, `INTERRUPTED` y `NEEDS_REVIEW` no son estados de frontmatter.
- Los wrappers usan marcadores temporales en `~/.local/state/ai-rag/markers/` y registran archivos modificados por instantánea; no crean documentos Markdown.
- `scripts/session-track.py finalize --doc` o `set-doc` vincula un documento definitivo existente; `--create-handoff` escribe solo en `handoff/pending/`. No se crea una nota permanente de sesión por ejecución.

## 9. Stow y control de versiones

- Edita archivos en la fuente de Stow: `~/dotfiles/ai-rag/Documents/AI-RAG/`.
- Aplica los enlaces con GNU Stow desde `~/dotfiles` usando el paquete `ai-rag`; `.stowrc` establece `--no-folding`.
- Nunca uses `stow --adopt`. Nunca ejecutes `git add .`; prepara solo archivos específicos cuando se solicite.
- No modifiques dotfiles no relacionados ni la configuración de shell o de agentes como parte del trabajo de la base de conocimiento.
