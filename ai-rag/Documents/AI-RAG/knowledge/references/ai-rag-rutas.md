---
id: knowledge-referencias-rutas-ai-rag
title: "Referencia rápida de rutas y estados de AI-RAG"
type: knowledge
status: VERIFIED
created: 2026-12-22
updated: 2026-12-22
project: ai-rag
tags:
  - ai-rag
  - referencia
  - rutas
  - estados
tools:
  - terminal
confidence: high
related:
  - ../../INDEX.md
  - ../../CONVENTIONS.md
  - ../technical/ai-rag-runtime.md
  - ../../architecture/system/workspace.md
---

# Referencia rápida de rutas y estados de AI-RAG

## Ubicaciones

| Ruta | Contenido |
| --- | --- |
| `~/dotfiles/ai-rag/Documents/AI-RAG/` | Fuente canónica del paquete Stow `ai-rag`; se edita aquí. |
| `~/Documents/AI-RAG/` | Destino de lectura y edición formado por symlinks por archivo. |
| `~/.local/state/ai-rag/sessions/` | JSON de estado de runtime por sesión; fuera del repositorio. |
| `~/.local/state/ai-rag/markers/` | Marcadores temporales de instantánea de archivos. |
| `decisions/ADR/` | Decisiones arquitectónicas y técnicas. |
| `handoff/pending/` | Transferencias temporales entre agentes; no es archivo. |
| `research/active/<nombre>/` | Investigación abierta con fuentes, hipótesis, evidencia y análisis. |
| `research/archive/<nombre>/` | Investigación completada; sus conclusiones se promueven a documentos definitivos. |

## Destinos documentales

| Necesidad | Ubicación |
| --- | --- |
| Hecho reutilizable o explicación | `knowledge/concepts/`, `knowledge/technical/` o `knowledge/references/` |
| Procedimiento verificado | `runbooks/<categoría>/` |
| Decisión importante con alternativas | `decisions/ADR/` |
| Estado construido del sistema o flujo | `architecture/system/`, `architecture/workflows/`, `architecture/standards/` |
| Intención, alcance y progreso | `projects/<categoría>/<proyecto>/` |
| Investigación con evidencia trazable | `research/active/<nombre>/` |
| Continuidad temporal entre agentes | `handoff/pending/` |

## Estados

| Contexto | Valores |
| --- | --- |
| Frontmatter Markdown | `VERIFIED`, `ASSUMED`, `PROPOSED`, `PENDING`, `OBSOLETE` |
| Runtime local | `ACTIVE`, `COMPLETED`, `INTERRUPTED`, `NEEDS_REVIEW` |
| Confianza | `high`, `medium`, `low` |

## Reglas de enlace

- Enlaces Markdown relativos con `.md`; sin wikilinks ni rutas absolutas.
- Un documento canónico por conocimiento; los derivados enlazan al original.
- No hay notas permanentes de sesión, notas de borrador, cola de aprobación ni handoffs archivados.
- Los documentos de proyecto enlazan conocimiento genérico en lugar de copiarlo.

## Documentos relacionados

- [Runtime de sesiones de AI-RAG](../technical/ai-rag-runtime.md)
- [Arquitectura del espacio de trabajo](../../architecture/system/workspace.md)
- [Convenciones de documentos](../../CONVENTIONS.md)

## Fuentes

- [AGENTS.md](../../AGENTS.md), [RULES.md](../../RULES.md) y [CONVENTIONS.md](../../CONVENTIONS.md), 2026-12-22.
- Inspección del paquete Stow y del estado de runtime local realizada el 2026-12-22.
