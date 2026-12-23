---
id: architecture-workspace-ai-rag
title: "Arquitectura del espacio de trabajo AI-RAG"
type: architecture
status: VERIFIED
created: 2026-12-22
updated: 2026-12-22
project: ai-rag
tags:
  - ai-rag
  - arquitectura
  - stow
  - runtime
tools:
  - opencode
  - hermes
  - terminal
confidence: high
related:
  - ../../INDEX.md
  - ../../AGENTS.md
  - ../../RULES.md
  - ../../CONVENTIONS.md
  - ../workflows/documentation.md
  - ../../decisions/ADR/ADR-0002-estructura-portable-ai-rag.md
  - ../../projects/development/ai-rag/overview.md
  - ../../knowledge/technical/ai-rag-runtime.md
  - ../../runbooks/maintenance/operar-sesiones-runtime.md
---

# Arquitectura del espacio de trabajo AI-RAG

## Estado actual

**Observado:** 2026-12-22

AI-RAG es una base de conocimiento Markdown portable gestionada con GNU Stow. La fuente canónica es `~/dotfiles/ai-rag/Documents/AI-RAG/`; el destino de lectura y edición es `~/Documents/AI-RAG/`, compuesto por symlinks por archivo gracias a `--no-folding`. No contiene configuración personal de agentes, plugins, hooks ni bases de datos.

## Componentes

| Componente | Responsabilidad |
| --- | --- |
| Documentos raíz | Gobernanza, contexto, índice y convenciones compartidas ([INDEX.md](../../INDEX.md), [AGENTS.md](../../AGENTS.md), [RULES.md](../../RULES.md), [CONVENTIONS.md](../../CONVENTIONS.md)). |
| `agents/` | Guías de inicio e integración de OpenCode y Hermes fuera de la configuración personal. |
| `decisions/ADR/` | Decisiones arquitectónicas y técnicas con alternativas y consecuencias. |
| `architecture/` | Estado construido del sistema y de los flujos. |
| `knowledge/` | Hechos reutilizables, conocimiento técnico y referencias de consulta permanente. |
| `projects/` | Intención, alcance y progreso de proyectos reales. |
| `runbooks/` | Procedimientos operativos verificados. |
| `research/` | Investigaciones activas y archivadas por directorio, con evidencia trazable. |
| `handoff/pending/` | Transferencias temporales entre agentes o momentos; no es archivo histórico. |
| `scripts/` | Automatización local de runtime, handoffs y validación. |
| `templates/` | Plantillas canónicas para documentos técnicos. |

## Límites y dependencias

- **Entrada:** Markdown y enlaces relativos; búsqueda determinista con `rg`.
- **Persistencia documental:** fuente de Stow en `~/dotfiles/ai-rag/Documents/AI-RAG/`; el destino no se edita a mano.
- **Estado operativo:** `~/.local/state/ai-rag/` (sobrescribible con `AI_RAG_STATE_DIR` o `--state-dir`). Incluye JSON por sesión en `sessions/` y marcadores temporales en `markers/`. Queda fuera de Stow y del repositorio.
- **Dependencias locales:** Python 3 con biblioteca estándar y PyYAML disponible, Bash y GNU Stow. No hay servicios, bases vectoriales ni dependencias nuevas.
- **Agentes:** OpenCode y Hermes se inician desde la fuente canónica o con wrappers; Hermes no carga `AGENTS.md` en el destino con symlinks, mientras que OpenCode `2.6.6` sí lo cargó en el destino durante la verificación del 2026-12-22; la documentación no depende de ellos.

## Flujos construidos

- [Flujo documental y de runtime](../workflows/documentation.md): cómo se documenta el trabajo sin notas permanentes de sesión y cómo se vincula el runtime.
- [Hechos de runtime](../../knowledge/technical/ai-rag-runtime.md) y [operación de sesiones](../../runbooks/maintenance/operar-sesiones-runtime.md): detalle verificado y procedimiento.

## Decisiones relacionadas

- [ADR-0001: Iniciar agentes desde la fuente canónica de Stow](../../decisions/ADR/ADR-0001-iniciar-agentes-desde-fuente-stow.md).
- [ADR-0002: Estructura portable y runtime independiente de agentes](../../decisions/ADR/ADR-0002-estructura-portable-ai-rag.md).

## Notas de cambios

- 2026-12-22 — Documento creado tras el rediseño portable y la retirada de la captura específica de OpenCode.
- 2026-12-22 — Ajustada la nota de agentes tras verificar que OpenCode carga `AGENTS.md` también en el destino; Hermes sigue requiriendo la fuente canónica o el wrapper.

## Fuentes

- Inspección de la fuente canónica, el destino Stow y `scripts/` realizada el 2026-12-22.
- [AGENTS.md](../../AGENTS.md), [RULES.md](../../RULES.md) y [CONVENTIONS.md](../../CONVENTIONS.md).
- [Proyecto AI-RAG](../../projects/development/ai-rag/overview.md), 2026-12-22.
