# AI-RAG — Índice de conocimiento

Punto de entrada principal de la base de conocimiento técnico persistente en `~/Documents/AI-RAG`.

Este espacio de trabajo registra qué se hizo, por qué, qué cambió, qué funcionó o falló y cómo continuar. Es compartido por humanos, OpenCode, Hermes y agentes futuros mediante Markdown plano y búsqueda determinista en el sistema de archivos.

## Empezar aquí

Lee en este orden antes de empezar a trabajar:

1. [AGENTS.md](AGENTS.md) — instrucciones universales para agentes.
2. [CONTEXT.md](CONTEXT.md) — entorno, espacio de trabajo y preferencias.
3. [RULES.md](RULES.md) — etiquetas de estado, reglas de integridad y flujo de promoción.
4. [CONVENTIONS.md](CONVENTIONS.md) — esquema de metadatos, enlaces, nombres y plantillas.

## Mapa de directorios

| Directorio | Propósito | Punto de entrada |
| --- | --- | --- |
| `architecture/` | Estado actual construido de los sistemas | [architecture/README.md](architecture/README.md) |
| `decisions/` | ADR y razonamiento de decisiones | [decisions/README.md](decisions/README.md) |
| `drafts/` | Notas de trabajo no verificadas | [drafts/README.md](drafts/README.md) |
| `handoff/` | Handoffs operativos entre agentes y cola de revisión humana | [handoff/README.md](handoff/README.md) |
| `knowledge/` | Conceptos, hechos técnicos y referencias reutilizables | [knowledge/README.md](knowledge/README.md) |
| `projects/` | Intención, alcance y progreso de proyectos | [projects/README.md](projects/README.md) |
| `research/` | Investigaciones abiertas y hallazgos validados | [research/README.md](research/README.md) |
| `runbooks/` | Procedimientos accionables verificados | [runbooks/README.md](runbooks/README.md) |
| `sessions/` | Evidencia histórica de sesiones de trabajo | [sessions/README.md](sessions/README.md) |
| `templates/` | Plantillas de documentos canónicas | [templates/README.md](templates/README.md) |
| `agents/` | Instrucciones de integración específicas por agente | [agents/README.md](agents/README.md) |
| `scripts/` | Herramientas locales de operación y validación | [scripts/README.md](scripts/README.md) |

## Documentos importantes

- [CHANGELOG.md](CHANGELOG.md) — cambios en la base de conocimiento.
- [handoff/TO-REVIEW.md](handoff/TO-REVIEW.md) — cola de revisión activa.
- [templates/session.md](templates/session.md) — estructura obligatoria del registro de sesión.
- [templates/handoff.md](templates/handoff.md) — estructura de handoff operativo entre agentes.
- [scripts/validate.py](scripts/validate.py) — validación de estructura, metadatos y enlaces.
- [scripts/check-docs.py](scripts/check-docs.py) — recordatorio de sesiones activas y handoffs incompletos.
- [scripts/session-track.py](scripts/session-track.py) — estado de runtime, captura, finalización y recuperación de sesiones.
- [handoff/2026-12-22-flujo-operativo-multiagente.md](handoff/2026-12-22-flujo-operativo-multiagente.md) — handoff operativo de la implementación multiagente.
- [handoff/2026-12-22-continuacion-captura-sesiones.md](handoff/2026-12-22-continuacion-captura-sesiones.md) — handoff de continuación de captura de sesiones.

## Proyectos activos

- [projects/development/ai-rag.md](projects/development/ai-rag.md) — proyecto de memoria técnica compartida y flujo operativo multiagente.

Áreas de proyectos existentes:

- [projects/homelab/README.md](projects/homelab/README.md)
- [projects/development/README.md](projects/development/README.md)
- [projects/career/README.md](projects/career/README.md)

## Conocimiento y reportes recientes

- [research/ai-rag-workspace-audit-recovery.md](research/ai-rag-workspace-audit-recovery.md) — informe de auditoría, recuperación e implementación de este espacio de trabajo (2026-12-22).
- [research/ai-rag-operational-workflow.md](research/ai-rag-operational-workflow.md) — informe de arquitectura operativa, integración de agentes, automatización y pruebas (2026-12-22).
- [research/ai-rag-session-capture.md](research/ai-rag-session-capture.md) — auditoría de ciclo de vida, estado de runtime, captura, finalización, recuperación y pruebas (2026-12-22).
- [sessions/archive/2026-12-22-ai-rag-audit-recovery.md](sessions/archive/2026-12-22-ai-rag-audit-recovery.md) — registro de sesión del trabajo de recuperación.
- [sessions/archive/2026-12-22-spanish-translation.md](sessions/archive/2026-12-22-spanish-translation.md) — registro de sesión de la traducción al español.
- [sessions/archive/2026-12-22-flujo-operativo-multiagente.md](sessions/archive/2026-12-22-flujo-operativo-multiagente.md) — registro de sesión del flujo operativo multiagente.
- [sessions/archive/2026-12-22-captura-sesiones-runtime.md](sessions/archive/2026-12-22-captura-sesiones-runtime.md) — registro de sesión de captura confiable de sesiones.

## Decisiones de arquitectura

- [decisions/ADR-0001-iniciar-agentes-desde-fuente-stow.md](decisions/ADR-0001-iniciar-agentes-desde-fuente-stow.md) — ADR aceptado: iniciar agentes desde la fuente canónica de Stow.

Las nuevas decisiones usan [templates/decision.md](templates/decision.md) y `decisions/ADR-NNNN-titulo-corto.md`.

## Runbooks

Todavía no hay runbooks verificados. Áreas:

- [runbooks/deployment/README.md](runbooks/deployment/README.md)
- [runbooks/maintenance/README.md](runbooks/maintenance/README.md)
- [runbooks/troubleshooting/README.md](runbooks/troubleshooting/README.md)

## Instrucciones de recuperación

Busca en este orden:

1. Este índice.
2. [CONTEXT.md](CONTEXT.md).
3. Documentos relevantes de proyecto y arquitectura.
4. Decisiones relevantes.
5. Conocimiento y runbooks.
6. Sesiones históricas cuando se necesite evidencia.

Comandos útiles desde la raíz del espacio de trabajo:

```bash
rg -n "<palabra-clave>" --glob '*.md'
rg -n '^id:|^type:|^status:|^project:' --glob '*.md'
rg --files --glob '*.md'
```

Los estados de frontmatter son `VERIFIED`, `ASSUMED`, `PROPOSED`, `PENDING` y `OBSOLETE`. Una sesión es evidencia histórica; los hechos reutilizables pertenecen a conocimiento, decisiones o arquitectura, y los procedimientos pertenecen a runbooks.

## Integración de agentes

- [agents/opencode.md](agents/opencode.md) — configuración verificada y flujo de trabajo de OpenCode.
- [agents/hermes.md](agents/hermes.md) — configuración verificada y flujo de trabajo de Hermes.
- [AGENTS.md](AGENTS.md) — instrucciones compartidas que ambos cargan cuando se inician en la fuente canónica o mediante los wrappers de `scripts/`.
- Inicio recomendado: `scripts/opencode-ai-rag.sh` y `scripts/hermes-ai-rag.sh`; iniciar en `~/Documents/AI-RAG` no carga el `AGENTS.md` del proyecto por la resolución de symlinks de Stow.
- Los wrappers registran estado de runtime local en `~/.local/state/ai-rag/`; OpenCode usa además el plugin local `.opencode/plugins/ai-rag-session.ts`; `scripts/session-track.py` consulta, finaliza y recupera sesiones.

## Convenciones y plantillas

- [CONVENTIONS.md](CONVENTIONS.md) — esquema canónico de frontmatter y reglas de escritura.
- [templates/README.md](templates/README.md) — lista de plantillas.
- [RULES.md](RULES.md) — reglas de integridad y promoción.
