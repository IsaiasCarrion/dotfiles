---
id: handoff-2026-12-22-001
title: "Continuación del flujo operativo multiagente"
type: handoff
status: PENDING
created: 2026-12-22
updated: 2026-12-22
project: ai-rag
tags:
  - handoff
  - operacion
  - agentes
tools:
  - opencode
  - hermes
  - terminal
confidence: high
related:
  - ../INDEX.md
  - ../AGENTS.md
  - ../research/ai-rag-operational-workflow.md
  - ../sessions/archive/2026-12-22-flujo-operativo-multiagente.md
---

# Continuación del flujo operativo multiagente

## Proyecto

- **Proyecto:** `ai-rag`

## Objetivo

Revisar y continuar la implementación del flujo operativo multiagente de AI-RAG a partir de la evidencia registrada, manteniendo la fuente canónica de Stow y los handoffs entre agentes.

## Estado actual

Verificado el 2026-12-22: el protocolo común, los tres niveles de documentación, los wrappers de inicio, los scripts de sesión/handoff/recordatorio, la plantilla de handoff, el proyecto AI-RAG, el ADR-0001 y el informe operativo están escritos en la fuente canónica. OpenCode y Hermes cargan `AGENTS.md` únicamente cuando se inician en la fuente canónica o mediante los wrappers; ambos leyeron documentos y la sesión de prueba. Los hooks globales no están activados. Los cambios de dotfiles siguen sin commit.

## Cambios realizados

- Actualizados `AGENTS.md`, `RULES.md`, `CONTEXT.md`, `CONVENTIONS.md`, `INDEX.md`, `CHANGELOG.md` y README de navegación relacionados.
- Corregidas las guías `agents/opencode.md` y `agents/hermes.md` con el comportamiento real verificado.
- Creados `templates/handoff.md`, `scripts/new-session.py`, `scripts/new-handoff.py`, `scripts/check-docs.py`, `scripts/opencode-ai-rag.sh` y `scripts/hermes-ai-rag.sh`.
- Creados `projects/development/ai-rag.md`, `decisions/ADR-0001-iniciar-agentes-desde-fuente-stow.md`, `research/ai-rag-operational-workflow.md`, el registro de sesión y este handoff.
- Actualizada la documentación de `handoff/`, `scripts/` y `templates/`.

## Evidencia

- `scripts/opencode-ai-rag.sh run --model ollama/qwen3.5:9b ...` leyó `INDEX.md` y el informe de auditoría y devolvió sus títulos H1 exactos.
- OpenCode creó la sesión temporal `session-2026-12-22-004` mediante `scripts/new-session.py` en `/tmp/opencode/ai-rag-opencode-test`.
- `scripts/hermes-ai-rag.sh -z ...` enumeró los archivos de lectura inicial de `AGENTS.md` y recuperó el ID y título de la sesión creada por OpenCode.
- OpenCode creó el handoff temporal `handoff-2026-12-22-002` en la copia temporal; Hermes leyó este handoff operativo y respondió con el proyecto, objetivo y próxima acción.
- `scripts/validate.py` en una copia temporal detectó ID duplicado, estado inválido, ruta `related` inexistente y enlaces rotos.
- La validación final del espacio de trabajo se registra en [research/ai-rag-operational-workflow.md](../research/ai-rag-operational-workflow.md) y en el registro de sesión.

## Problemas conocidos

- Iniciar OpenCode o Hermes en `~/Documents/AI-RAG` no carga `AGENTS.md` por la resolución de symlinks de Stow; usar los wrappers o la fuente canónica.
- No se instalaron hooks globales de Hermes ni plugins de OpenCode; requieren autorización, copia de seguridad y mantenimiento.
- Los cambios en `~/dotfiles` no están confirmados; la modificación preexistente de `bash/.bashrc` permanece intacta.
- La sincronización con Obsidian sigue siendo manual y revisada por humanos.

## Próximas acciones

1. Revisar el diff de `~/dotfiles` y confirmar solo los archivos previstos cuando el usuario lo decida; nunca ejecutar `git add .` ni commits automáticos.
2. Revisar este handoff y cerrar su estado cuando el trabajo de continuación termine.
3. Usar los wrappers y el protocolo común para el próximo trabajo real de proyecto; crear sesión/handoff solo según el nivel correspondiente.
4. Evaluar hooks/plugins solo si la operación manual demuestra una necesidad concreta y con autorización explícita.

## Archivos relevantes

- [INDEX.md](../INDEX.md)
- [AGENTS.md](../AGENTS.md)
- [CONVENTIONS.md](../CONVENTIONS.md)
- [research/ai-rag-operational-workflow.md](../research/ai-rag-operational-workflow.md)
- [projects/development/ai-rag.md](../projects/development/ai-rag.md)
- [decisions/ADR-0001-iniciar-agentes-desde-fuente-stow.md](../decisions/ADR-0001-iniciar-agentes-desde-fuente-stow.md)
- [sessions/archive/2026-12-22-flujo-operativo-multiagente.md](../sessions/archive/2026-12-22-flujo-operativo-multiagente.md)

## Fuentes

- Pruebas ejecutadas el 2026-12-22 con OpenCode `2.6.6` y Hermes `1.0.0`.
- [research/ai-rag-operational-workflow.md](../research/ai-rag-operational-workflow.md) y [sessions/archive/2026-12-22-flujo-operativo-multiagente.md](../sessions/archive/2026-12-22-flujo-operativo-multiagente.md).
