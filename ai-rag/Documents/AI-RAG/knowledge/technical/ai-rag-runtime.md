---
id: knowledge-runtime-ai-rag
title: "Runtime de sesiones de AI-RAG"
type: knowledge
status: VERIFIED
created: 2026-12-22
updated: 2026-12-22
project: ai-rag
tags:
  - ai-rag
  - runtime
  - opencode
  - hermes
tools:
  - terminal
  - opencode
  - hermes
confidence: high
related:
  - ../../INDEX.md
  - ../../AGENTS.md
  - ../../RULES.md
  - ../../architecture/system/workspace.md
  - ../../architecture/workflows/documentation.md
  - ../references/ai-rag-rutas.md
  - ../../runbooks/maintenance/operar-sesiones-runtime.md
  - ../../scripts/session-track.py
---

# Runtime de sesiones de AI-RAG

## Resumen

El estado de runtime registra evidencia auxiliar de las ejecuciones de agentes fuera del repositorio Markdown. No es un documento de sesión ni sustituye la documentación definitiva; no mezcla sus estados con el frontmatter.

## Hechos verificados

- **VERIFIED:** el estado por defecto vive en `~/.local/state/ai-rag/` y puede cambiarse con `AI_RAG_STATE_DIR` o `--state-dir`; no forma parte de Stow ni de la fuente Markdown.
- **VERIFIED:** cada sesión es un JSON atómico en `sessions/<runtime-id>.json` con bloqueo `state.lock`; el ID tiene formato `rt-YYYYMMDDTHHMMSSZ-<sufijo>`. Los marcadores temporales de instantánea viven en `markers/`.
- **VERIFIED:** los estados de runtime son `ACTIVE`, `COMPLETED`, `INTERRUPTED` y `NEEDS_REVIEW`. Solo una señal, un código de salida o una acción explícita justifican `INTERRUPTED` o `NEEDS_REVIEW`; la inactividad o el tiempo transcurrido no declaran interrupción.
- **VERIFIED:** los wrappers de OpenCode y Hermes inician la sesión en la fuente canónica, registran el objetivo de Hermes cuando existe, capturan archivos modificados por instantánea y cierran según salida o señal. Los comandos de inspección del agente no inician sesión.
- **VERIFIED:** el plugin local de OpenCode fue retirado en la v1.5. No hay configuración ni código específico de agentes en el paquete, ni se modificaron `~/.config/opencode/` o `~/.hermes/config.yaml`.
- **VERIFIED:** la captura no guarda la salida completa de comandos ni acciones individuales por herramienta en ninguno de los dos agentes. Los archivos modificados se detectan por comparación de `mtime` con el marcador temporal; la redacción de secretos es básica.
- **VERIFIED:** `scripts/session-track.py` conserva `start`, `activity`, `record-files`, `set-doc`, `set-handoff`, `complete`, `interrupt`, `needs-review`, `finalize`, `show`, `list` y `recover`. `finalize --doc` o `set-doc` vinculan un documento definitivo existente; `finalize --create-handoff` escribe solo en `handoff/pending/`; no se crea una nota permanente de sesión.
- **VERIFIED:** `recover --strict` detecta sesiones inactivas, interrumpidas, `NEEDS_REVIEW`, cambios sin documento, documentos vinculados inexistentes y handoffs pendientes incompletos o con marcadores. Sin `--mark-needs-review` es de solo lectura.

## Limitaciones

- La captura automática es parcial: no afirma comandos, decisiones ni resultados no observados.
- La documentación definitiva se actualiza manualmente; el runtime solo ayuda a detectar cambios sin documentar.
- Los estados de runtime no se usan para aprobar ni promover conocimiento.

## Documentos relacionados

- [Flujo documental y de runtime](../../architecture/workflows/documentation.md)
- [Referencia rápida de rutas y estados](../references/ai-rag-rutas.md)
- [Runbook: operar sesiones de runtime](../../runbooks/maintenance/operar-sesiones-runtime.md)
- [Guía de OpenCode](../../agents/opencode.md) y [guía de Hermes](../../agents/hermes.md)

## Fuentes

- `scripts/session-track.py`, `scripts/opencode-ai-rag.sh` y `scripts/hermes-ai-rag.sh`, inspeccionados el 2026-12-22.
- Pruebas controladas en estado temporal ejecutadas el 2026-12-22.
- [ADR-0002](../../decisions/ADR/ADR-0002-estructura-portable-ai-rag.md), 2026-12-22.
