---
id: project-ai-rag
title: "Proyecto AI-RAG"
type: project
status: VERIFIED
created: 2026-12-22
updated: 2026-12-22
project: ai-rag
tags:
  - ai-rag
  - conocimiento
  - agentes
tools:
  - opencode
  - hermes
  - terminal
confidence: high
related:
  - ../../INDEX.md
  - ../../AGENTS.md
  - ../../research/ai-rag-operational-workflow.md
  - ../../decisions/ADR-0001-iniciar-agentes-desde-fuente-stow.md
---

# Proyecto AI-RAG

## Objetivo

Mantener una memoria técnica persistente y compartida entre humanos y agentes (OpenCode, Hermes y futuros), con recuperación determinista en Markdown, trazabilidad de sesiones y handoffs operativos que no dependan del historial de conversación.

## Alcance

- **Incluido:** gobernanza Markdown, esquema de frontmatter, plantillas, registros de sesión, ADR, conocimiento, runbooks, handoffs operativos, scripts locales de apoyo y validación estructural.
- **Excluido:** bases de datos vectoriales, servicios nuevos, secretos, configuración global de agentes sin autorización y promoción automática a Obsidian.

## Estado actual

**Observado:** 2026-12-22

El espacio de trabajo está recuperado, traducido al español y validado. La fuente canónica es `~/dotfiles/ai-rag/Documents/AI-RAG/`; el destino `~/Documents/AI-RAG` usa symlinks de Stow por archivo. La integración verificada exige iniciar OpenCode y Hermes desde la fuente canónica o con los wrappers de `scripts/`, porque ambos ignoran `AGENTS.md` cuando se ejecutan en el destino. El flujo operativo, los tres niveles de documentación, los scripts de sesión/handoff y el validador están implementados. La captura de sesiones usa estado de runtime local separado del frontmatter: OpenCode mediante el plugin local `.opencode/plugins/ai-rag-session.ts` y Hermes mediante instantánea desde el wrapper; `session-track.py` finaliza, vincula y recupera sesiones sin hooks globales.

## Decisiones y arquitectura

- [ADR-0001: Iniciar agentes desde la fuente canónica de Stow](../../decisions/ADR-0001-iniciar-agentes-desde-fuente-stow.md).
- Arquitectura operativa e integración: [research/ai-rag-operational-workflow.md](../../research/ai-rag-operational-workflow.md).
- Captura de sesiones y estado de runtime: [research/ai-rag-session-capture.md](../../research/ai-rag-session-capture.md).
- Reglas y convenciones: [AGENTS.md](../../AGENTS.md), [RULES.md](../../RULES.md) y [CONVENTIONS.md](../../CONVENTIONS.md).

## Próximos pasos

1. Revisar y confirmar los cambios de dotfiles cuando el usuario lo decida, sin `git add .` ni commits automáticos.
2. Usar los wrappers para registrar runtime y finalizar sesiones significativas con `scripts/session-track.py finalize`; validar con `check-docs.py --strict`, `recover --strict` y `validate.py`.
3. Evaluar con autorización explícita hooks globales de Hermes para captura por herramienta solo si la operación lo requiere.

## Tareas pendientes y preguntas abiertas

- La sincronización con Obsidian sigue siendo manual y revisada por humanos.
- OpenCode usa un plugin local del proyecto; los hooks globales de Hermes no están activados y requieren autorización y copia de seguridad si se implementan.
- La captura de Hermes es por sesión e instantánea, sin acciones individuales por herramienta; la salida completa de comandos de OpenCode no se guarda.
- No hay contenido de arquitectura, conocimiento o runbooks fuera del propio proyecto AI-RAG.

## Fuentes

- [research/ai-rag-operational-workflow.md](../../research/ai-rag-operational-workflow.md), 2026-12-22.
- [sessions/archive/2026-12-22-ai-rag-audit-recovery.md](../../sessions/archive/2026-12-22-ai-rag-audit-recovery.md) y [sessions/archive/2026-12-22-spanish-translation.md](../../sessions/archive/2026-12-22-spanish-translation.md), 2026-12-22.
- [scripts/validate.py](../../scripts/validate.py) y [scripts/check-docs.py](../../scripts/check-docs.py), ejecutados el 2026-12-22.
