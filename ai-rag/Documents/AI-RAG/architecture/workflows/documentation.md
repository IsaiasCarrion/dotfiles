---
id: architecture-workflows-documentation
title: "Flujo documental y de runtime de AI-RAG"
type: architecture
status: VERIFIED
created: 2026-12-22
updated: 2026-12-22
project: ai-rag
tags:
  - ai-rag
  - documentacion
  - runtime
tools:
  - terminal
confidence: high
related:
  - ../../INDEX.md
  - ../../AGENTS.md
  - ../../RULES.md
  - ../../CONVENTIONS.md
  - ../system/workspace.md
  - ../../knowledge/technical/ai-rag-runtime.md
  - ../../runbooks/maintenance/operar-sesiones-runtime.md
  - ../../projects/development/ai-rag/overview.md
---

# Flujo documental y de runtime de AI-RAG

## Estado actual

**Observado:** 2026-12-22

El flujo separa la documentación permanente del estado operativo local. No existe un registro de sesión por ejecución ni un directorio de borradores: el conocimiento se escribe directamente en su ubicación definitiva y el runtime solo registra evidencia auxiliar.

## Flujo documental

1. **Leer y buscar:** [INDEX.md](../../INDEX.md), [CONTEXT.md](../../CONTEXT.md), [RULES.md](../../RULES.md), [CONVENTIONS.md](../../CONVENTIONS.md) y documentos temáticos.
2. **Elegir destino definitivo:** proyecto, arquitectura, conocimiento, runbook o ADR según [AGENTS.md](../../AGENTS.md). Una duda abierta usa `PENDING`/`PROPOSED` o `research/active/<nombre>/`.
3. **Escribir o actualizar:** un documento canónico por tema, con evidencia y enlaces relativos; no duplicar conocimiento genérico en proyectos.
4. **Promover investigación:** una investigación completada puede pasar a `research/archive/<nombre>/`; sus conclusiones útiles se promueven a conocimiento, proyecto, runbook, arquitectura o decisión.
5. **Continuidad temporal:** solo si otro agente debe continuar, crear `handoff/pending/YYYY-MM-DD-<tema>.md` con las ocho secciones obligatorias; la información importante ya debe estar en su documento definitivo. Al cerrar la continuidad, el handoff se retira o deja de enlazarse.
6. **Validar:** `python3 scripts/validate.py`, `python3 scripts/check-docs.py --strict` y `python3 scripts/session-track.py recover --strict`.

## Flujo de runtime

- Los wrappers de OpenCode y Hermes inician una sesión `ACTIVE` en `~/.local/state/ai-rag/sessions/`, toman un marcador temporal, ejecutan el agente en la fuente canónica y registran archivos modificados por instantánea.
- Al terminar, el wrapper marca `COMPLETED` con salida 0, `INTERRUPTED` ante señal o `NEEDS_REVIEW` ante código de salida no explicado. Solo la evidencia explícita justifica esos estados; el tiempo no declara interrupciones.
- El trabajo de solo lectura puede terminar sin documento (`documentation_required: false`). Si hubo cambios, `recover` informa que faltan por documentar hasta que se ejecute `session-track.py finalize --runtime "<rt>" --doc "<ruta>"` o `set-doc`.
- `finalize --create-handoff` escribe solo en `handoff/pending/`; `new-handoff.py` hace lo mismo. No se genera una nota de sesión automáticamente.
- La captura no incluye comandos ni herramientas individuales ni salida completa; esa limitación se documenta en [knowledge/technical/ai-rag-runtime.md](../../knowledge/technical/ai-rag-runtime.md).

## Límites

- La documentación Markdown no depende de OpenCode, Hermes ni de otra herramienta; las guías de agentes son solo integración.
- No hay cola permanente de aprobación ni archivo de handoffs completados.
- Los documentos de arquitectura describen el estado construido; las reglas normativas siguen siendo [AGENTS.md](../../AGENTS.md), [RULES.md](../../RULES.md) y [CONVENTIONS.md](../../CONVENTIONS.md).

## Decisiones relacionadas

- [ADR-0002: Estructura portable y runtime independiente de agentes](../../decisions/ADR/ADR-0002-estructura-portable-ai-rag.md).

## Notas de cambios

- 2026-12-22 — Documento creado con el rediseño de documentación portable y runtime sin sesiones permanentes.

## Fuentes

- [AGENTS.md](../../AGENTS.md), [RULES.md](../../RULES.md) y [CONVENTIONS.md](../../CONVENTIONS.md), 2026-12-22.
- `scripts/session-track.py`, `scripts/opencode-ai-rag.sh` y `scripts/hermes-ai-rag.sh`, 2026-12-22.
- [Proyecto AI-RAG](../../projects/development/ai-rag/overview.md), 2026-12-22.
