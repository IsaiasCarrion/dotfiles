# Convenciones de documentos

Reglas de formato, metadatos y estructura del espacio de trabajo. Las etiquetas de estado están definidas en [RULES.md](RULES.md); el comportamiento de los agentes está en [AGENTS.md](AGENTS.md). Este archivo define cómo se ve un documento y cómo se enlaza.

Aplica a todo documento técnico. Están exentos de frontmatter YAML: los seis documentos raíz de gobernanza (`AGENTS.md`, `INDEX.md`, `CONTEXT.md`, `RULES.md`, `CONVENTIONS.md`, `CHANGELOG.md`), los archivos `README.md` de navegación, la cola activa en [handoff/TO-REVIEW.md](handoff/TO-REVIEW.md) y las plantillas con marcadores bajo `templates/`. Las guías específicas de agentes bajo `agents/` siguen el esquema normal.

## 1. Esquema de frontmatter

Todo documento técnico comienza con frontmatter YAML:

```yaml
---
id: session-2026-12-22-001
title: "Sesión técnica de ejemplo"
type: session
status: VERIFIED
created: 2026-12-22
updated: 2026-12-22
project: homelab
tags:
  - proxmox
  - infraestructura
tools:
  - opencode
  - terminal
source:
  - path: projects/homelab/README.md
related:
  - decisions/ADR-0001-ejemplo.md
confidence: high
---
```

### Campos obligatorios

| Campo | Contenido |
| --- | --- |
| `id` | Identificador único en minúsculas. Ver formatos de ID abajo. Nunca se reutiliza. |
| `title` | Título legible por humanos, que coincide con el H1. |
| `type` | Uno de: `session`, `project`, `decision`, `architecture`, `knowledge`, `research`, `runbook`, `handoff`, `draft`. |
| `status` | `VERIFIED`, `ASSUMED`, `PROPOSED`, `PENDING` u `OBSOLETE` (ver [RULES.md](RULES.md)). |
| `created` | `YYYY-MM-DD`, fecha de primera creación. Nunca se cambia después. |
| `updated` | `YYYY-MM-DD`, fecha del último cambio sustantivo. |
| `project` | Slug del proyecto en kebab-case minúscula, o `general`. |
| `tags` | Lista de palabras clave cortas en minúsculas; puede quedar vacía solo si de verdad no aplica ninguna. |
| `confidence` | `high`, `medium` o `low`. |

### Campos opcionales

| Campo | Contenido |
| --- | --- |
| `tools` | Lista de herramientas o agentes usados o descritos (por ejemplo `opencode`, `hermes`, `terminal`, `proxmox`). |
| `source` | Lista de entradas de procedencia. Cada entrada es una ruta relativa como string o un mapeo con `path` y `note` opcional. La evidencia puede describir un comando u observación. |
| `related` | Lista de rutas relativas a documentos relacionados, resueltas desde el directorio del documento. |

No inventes metadatos cuando la información no está disponible. Usa `PENDING`/`medium` o `low` como confianza y describe la brecha en el cuerpo. No agregues campos que ninguna herramienta ni lector consuma.

### Formatos de ID

| Tipo | Patrón | Ejemplo |
| --- | --- | --- |
| `session` | `session-YYYY-MM-DD-NNN` | `session-2026-12-22-001` |
| `decision` | `adr-NNNN-titulo-corto` | `adr-0001-base-conocimiento-markdown` |
| `project` | `project-titulo-corto` | `project-homelab` |
| `architecture` | `architecture-titulo-corto` | `architecture-distribucion-proxmox` |
| `knowledge` | `knowledge-titulo-corto` | `knowledge-integracion-opencode` |
| `research` | `research-titulo-corto` | `research-auditoria-ai-rag` |
| `runbook` | `runbook-titulo-corto` | `runbook-desplegar-servicio-docker` |
| `handoff` | `handoff-YYYY-MM-DD-NNN` | `handoff-2026-12-22-001` |
| `draft` | `draft-titulo-corto` | `draft-notas-dns` |

Los ID deben ser únicos en todo el espacio de trabajo. Usa kebab-case minúscula después del prefijo de tipo.

## 2. Nombres de archivo

- Minúsculas, ASCII, `kebab-case`, `.md`. Sin espacios, acentos ni fechas en nombres de directorios.
- Descriptivos y específicos: `pve-backup-job-layout.md`, no `notes2.md`.
- Decisiones: `decisions/ADR-0001-titulo-corto.md` (nombre de archivo con prefijo `ADR-` en mayúsculas como convención establecida; ID en minúsculas `adr-`).
- Runbooks: `<accion>-<objeto>.md` — `deploy-docker-service.md`, `rotate-ssh-keys.md`, `diagnose-dns-resolution.md`.
- Notas de investigación: `<pregunta-slug>.md`.
- Notas de sesión: `sessions/active/YYYY-MM-DD-<tema>.md`; al cerrar se mueven a `sessions/archive/YYYY-MM-DD-<tema>.md`.
- Handoffs operativos: `handoff/YYYY-MM-DD-<tema>.md`; no son la cola de revisión humana `handoff/TO-REVIEW.md`.
- Un tema por archivo. Si un nombre de archivo necesita "y", probablemente sean dos documentos.

## 3. Fechas y hora

- Fechas: `YYYY-MM-DD`. Marcas de tiempo, cuando se necesiten: `YYYY-MM-DD HH:MM` con la zona horaria indicada.
- Las versiones y hashes se copian literalmente.
- Las afirmaciones "actual" llevan una fecha `Observado:`.

## 4. Enlaces

- Solo enlaces Markdown relativos, con destinos resueltos desde la ubicación del archivo. No se usan wikilinks (`[[...]]`), para que los enlaces funcionen fuera de Obsidian.
- Incluye la extensión `.md` en enlaces a documentos.
- Enlaza al archivo destino, no a un encabezado, salvo que el encabezado sea estable.
- Todo enlace debe resolver. Un enlace a un archivo inexistente es un defecto, no un marcador de posición.
- Agrega descubribilidad bidireccional: un documento nuevo se enlaza desde el README de su directorio, desde [INDEX.md](INDEX.md) o desde un documento relacionado.

## 5. Estructura

- Exactamente un H1, idéntico a `title`.
- H2 para secciones principales, H3 para subsecciones. No saltes niveles.
- Párrafos cortos, listas para enumeraciones, tablas para comparar opciones o estados.
- Usa los nombres de sección estables de las plantillas para que los documentos se puedan escanear de forma predecible.
- Coloca las preguntas abiertas en una sección `## Preguntas abiertas`, no dentro de la prosa.
- Coloca la evidencia en una sección final `## Fuentes`.

## 6. Bloques de código y comandos

- Encierra siempre los bloques de código con un lenguaje: `bash`, `yaml`, `ini`, `text`, `json`, `nftables`, `python`.
- Los comandos se escriben sin caracteres de prompt, uno por línea.
- La salida esperada va en un bloque `text` separado etiquetado "Salida esperada", nunca mezclada con el comando.
- Los marcadores usan corchetes angulares: `<host>`, `<interfaz>`, `<api-token>`. Explica cada marcador una vez.
- Sin secretos reales, tokens, hashes de secretos ni datos personales en bloques de código.
- Marca los comandos destructivos con una advertencia explícita inmediatamente antes del bloque.

## 7. Tipos de documento y plantillas

Las plantillas viven en `templates/`:

| Tipo | Plantilla | Responsabilidad |
| --- | --- | --- |
| `session` | [templates/session.md](templates/session.md) | Registro histórico de una sesión de trabajo significativa |
| `decision` | [templates/decision.md](templates/decision.md) | ADR: contexto, decisión, consecuencias y alternativas |
| `knowledge` | [templates/knowledge.md](templates/knowledge.md) | Explicación reutilizable o hecho del entorno |
| `research` | [templates/research.md](templates/research.md) | Pregunta abierta, hallazgos, opciones y recomendación |
| `runbook` | [templates/runbook.md](templates/runbook.md) | Procedimiento accionable verificado con reversión |
| `project` | [templates/project.md](templates/project.md) | Intención, alcance, estado y próximos pasos del proyecto |
| `handoff` | [templates/handoff.md](templates/handoff.md) | Continuidad operativa entre agentes con ocho secciones obligatorias |

Los registros de sesión deben cubrir todas las secciones obligatorias de [templates/session.md](templates/session.md): identificación, estado inicial, trabajo realizado, resultados, decisiones, problemas, estado final, suposiciones, handoff y fuentes. Los handoffs operativos usan [templates/handoff.md](templates/handoff.md) con Proyecto, Objetivo, Estado actual, Cambios realizados, Evidencia, Problemas conocidos, Próximas acciones y Archivos relevantes. Las colas de revisión humana usan el formato fijo de [handoff/TO-REVIEW.md](handoff/TO-REVIEW.md).

## 8. Comandos y procedimientos

Un documento que indica ejecutar algo debe contener: propósito, contexto de ejecución (host, usuario, privilegios, directorio de trabajo), requisitos previos, el comando exacto, resultado esperado, verificación, condiciones de fallo conocidas y reversión cuando se modifica el estado.

- Los comandos realmente ejecutados se marcan `Tested: YYYY-MM-DD on <host>`.
- Los comandos no ejecutados se marcan `Sin probar — derivado de <fuente>` y no se describen como procedimiento verificado.
- Nunca presentes salida inventada. Si no se conoce la salida exacta, describe el criterio de éxito.

## 9. Sección de fuentes

Termina los documentos sustantivos con:

```markdown
## Fuentes

- `systemctl status <unit>` en `<host>`, 2026-02-14.
- `<ruta-relativa-al-repo>`, líneas 10–42.
- <Título>, <url> (consultado 2026-02-14).
```

## 10. Actualizar un documento

- Actualiza `updated:` en cada edición sustantiva. Las correcciones de erratas no cuentan.
- Agrega una sección breve `## Notas de cambios` solo para decisiones, documentos de arquitectura y runbooks; añade una línea fechada por cada cambio significativo.
- Nunca reescribas afirmaciones históricas aceptadas: supersédelas (ver [RULES.md](RULES.md)).
- Cuando el contenido se divida, mueva o combine, deja un puntero en la ubicación anterior o márcalo `OBSOLETE`.
- Mantén los documentos por debajo de unas 300 líneas. Más allá de eso, divide por tema, no por número de página.
- Actualiza `INDEX.md` al agregar, mover o quitar un documento descubrible.

## 11. Estado de runtime de sesiones

- Ubicación por defecto: `~/.local/state/ai-rag/` (`AI_RAG_STATE_DIR` o `--state-dir` para pruebas). No es parte del paquete Stow ni de la fuente Markdown.
- Cada sesión de runtime es un JSON atómico en `sessions/<runtime-id>.json`, con ID `rt-YYYYMMDDTHHMMSSZ-<sufijo>`, agente, proyecto, espacio de trabajo, marcas de tiempo, estado de runtime, acciones capturadas, archivos modificados y vínculos opcionales al documento de sesión y al handoff.
- Estados de runtime: `ACTIVE`, `COMPLETED`, `INTERRUPTED`, `NEEDS_REVIEW`. Son distintos de los estados de frontmatter de la sección 1.
- `~/.local/state/ai-rag/context.json` comparte proyecto y directorio de estado con el plugin local de OpenCode; los marcadores temporales de instantánea viven en `~/.local/state/ai-rag/markers/`.
- El documento Markdown de sesión y el handoff operativo se crean o vinculan con `scripts/session-track.py finalize` solo cuando existe trabajo significativo; un documento de sesión generado nace con `status: PENDING` y debe revisarse antes de cerrarse.

## 12. Stow y control de versiones

- Edita archivos en la fuente de Stow: `~/dotfiles/ai-rag/Documents/AI-RAG/`.
- Aplica los enlaces con GNU Stow desde `~/dotfiles` usando el paquete `ai-rag`; `.stowrc` establece `--no-folding`.
- Nunca uses `stow --adopt`. Nunca ejecutes `git add .`; prepara solo archivos específicos cuando se solicite.
- No modifiques dotfiles no relacionados ni la configuración de shell como parte del trabajo de la base de conocimiento.
