# AI-RAG — Índice de conocimiento

Punto de entrada principal de la base de conocimiento técnico persistente en `~/Documents/AI-RAG`.

Este espacio de trabajo es un sistema Markdown portable, compartido por humanos y agentes (OpenCode, Hermes y herramientas futuras) mediante búsqueda determinista en el sistema de archivos. No contiene configuración específica de agentes.

## Empezar aquí

Lee en este orden antes de empezar a trabajar:

1. [AGENTS.md](AGENTS.md) — instrucciones universales para agentes.
2. [CONTEXT.md](CONTEXT.md) — entorno, espacio de trabajo y preferencias.
3. [RULES.md](RULES.md) — etiquetas de estado, integridad, promoción y runtime.
4. [CONVENTIONS.md](CONVENTIONS.md) — metadatos, nombres, enlaces y plantillas.

## Mapa de directorios

| Directorio | Propósito | Punto de entrada |
| --- | --- | --- |
| `agents/` | Guías de integración específicas por agente | [agents/README.md](agents/README.md) |
| `architecture/` | Estado actual construido de sistemas y flujos | [architecture/README.md](architecture/README.md) |
| `decisions/` | ADR y razonamiento de decisiones | [decisions/README.md](decisions/README.md) |
| `handoff/` | Transferencias temporales entre agentes | [handoff/README.md](handoff/README.md) |
| `knowledge/` | Conceptos, hechos técnicos y referencias de consulta | [knowledge/README.md](knowledge/README.md) |
| `projects/` | Intención, alcance y progreso de proyectos | [projects/README.md](projects/README.md) |
| `research/` | Investigaciones abiertas y archivadas | [research/README.md](research/README.md) |
| `runbooks/` | Procedimientos accionables verificados | [runbooks/README.md](runbooks/README.md) |
| `scripts/` | Herramientas locales de operación y validación | [scripts/README.md](scripts/README.md) |
| `templates/` | Plantillas de documentos canónicas | [templates/README.md](templates/README.md) |

## Documentos importantes

- [CHANGELOG.md](CHANGELOG.md) — cambios en la base de conocimiento.
- [templates/handoff.md](templates/handoff.md) — estructura de handoff temporal.
- [scripts/validate.py](scripts/validate.py) — validación de estructura, metadatos, enlaces, referencias obsoletas, huérfanos, permisos y Stow.
- [scripts/check-docs.py](scripts/check-docs.py) — comprobación de handoffs pendientes.
- [scripts/session-track.py](scripts/session-track.py) — estado de runtime, finalización y recuperación.
- [runbooks/maintenance/operar-sesiones-runtime.md](runbooks/maintenance/operar-sesiones-runtime.md) — procedimiento para operar el runtime y los handoffs.

## Proyectos activos

- [projects/development/ai-rag/overview.md](projects/development/ai-rag/overview.md) — proyecto AI-RAG: memoria técnica portable y runtime independiente de agentes.

Áreas disponibles para proyectos futuros: `projects/career/`, `projects/development/` y `projects/homelab/`. Crea solo el proyecto y los archivos opcionales que tengan contenido real.

## Arquitectura, conocimiento y runbooks

- [architecture/README.md](architecture/README.md) — estado construido; incluye [workspace.md](architecture/system/workspace.md) y [documentation.md](architecture/workflows/documentation.md).
- [knowledge/README.md](knowledge/README.md) — conocimiento reutilizable; incluye [runtime de AI-RAG](knowledge/technical/ai-rag-runtime.md) y [referencia rápida de rutas y estados](knowledge/references/ai-rag-rutas.md).
- [runbooks/README.md](runbooks/README.md) — procedimientos; incluye [operar sesiones de runtime](runbooks/maintenance/operar-sesiones-runtime.md).

## Decisiones de arquitectura

- [ADR-0001: Iniciar agentes desde la fuente canónica de Stow](decisions/ADR/ADR-0001-iniciar-agentes-desde-fuente-stow.md) — ADR aceptado sobre el inicio de agentes.
- [ADR-0002: Estructura portable y runtime independiente de agentes](decisions/ADR/ADR-0002-estructura-portable-ai-rag.md) — ADR aceptado sobre la jerarquía actual y la retirada de configuración específica de agentes.

Las nuevas decisiones usan [templates/decision.md](templates/decision.md) y `decisions/ADR/ADR-NNNN-titulo-corto.md`.

## Investigación y handoffs

- [research/README.md](research/README.md) — estructura para investigaciones desde cero; no hay investigaciones activas registradas.
- [handoff/pending/README.md](handoff/pending/README.md) — handoffs temporales; no hay handoffs pendientes registrados.

## Instrucciones de recuperación

Busca en este orden:

1. Este índice.
2. [CONTEXT.md](CONTEXT.md).
3. Documentos relevantes de proyecto y arquitectura.
4. Decisiones relevantes.
5. Conocimiento y runbooks.
6. Investigación activa o handoff pendiente solo si la tarea está en curso o debe continuar.

Comandos útiles desde la raíz del espacio de trabajo:

```bash
rg -n "<palabra-clave>" --glob '*.md'
rg -n '^id:|^type:|^status:|^project:' --glob '*.md'
rg --files --glob '*.md'
```

Los estados de frontmatter son `VERIFIED`, `ASSUMED`, `PROPOSED`, `PENDING` y `OBSOLETE`. Los estados de runtime (`ACTIVE`, `COMPLETED`, `INTERRUPTED`, `NEEDS_REVIEW`) viven fuera del repositorio.

## Integración de agentes

- [agents/opencode.md](agents/opencode.md) — integración verificada y flujo de trabajo de OpenCode.
- [agents/hermes.md](agents/hermes.md) — integración verificada y flujo de trabajo de Hermes.
- [AGENTS.md](AGENTS.md) — instrucciones compartidas que ambos cargan cuando se inician en la fuente canónica o mediante los wrappers de `scripts/`.
- Inicio recomendado: `scripts/opencode-ai-rag.sh` y `scripts/hermes-ai-rag.sh`; Hermes no carga el `AGENTS.md` del proyecto iniciado en `~/Documents/AI-RAG` por la contención de symlinks de Stow, mientras que OpenCode `2.6.6` sí lo cargó en el destino durante la verificación del 2026-12-22. Los wrappers siguen siendo la vía uniforme de inicio y captura de runtime.
- Los wrappers registran estado de runtime local en `~/.local/state/ai-rag/` y archivos modificados por instantánea; no hay plugin local ni hooks globales. `scripts/session-track.py` consulta, finaliza y recupera sesiones.

## Convenciones y plantillas

- [CONVENTIONS.md](CONVENTIONS.md) — esquema canónico de frontmatter y reglas de escritura.
- [templates/README.md](templates/README.md) — lista de plantillas.
- [RULES.md](RULES.md) — reglas de integridad, promoción, investigación y runtime.
