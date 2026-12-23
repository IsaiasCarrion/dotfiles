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
  - portabilidad
tools:
  - opencode
  - hermes
  - terminal
confidence: high
related:
  - ../../../INDEX.md
  - ../../../AGENTS.md
  - ../../../RULES.md
  - ../../../CONVENTIONS.md
  - ../../../architecture/system/workspace.md
  - ../../../architecture/workflows/documentation.md
  - ../../../knowledge/technical/ai-rag-runtime.md
  - ../../../runbooks/maintenance/operar-sesiones-runtime.md
  - ../../../decisions/ADR/ADR-0001-iniciar-agentes-desde-fuente-stow.md
  - ../../../decisions/ADR/ADR-0002-estructura-portable-ai-rag.md
---

# Proyecto AI-RAG

## Objetivo

Mantener una memoria técnica persistente y compartida entre humanos y agentes (OpenCode, Hermes y futuros), con recuperación determinista en Markdown, documentación portable y estado de runtime independiente de los agentes.

## Alcance

- **Incluido:** gobernanza Markdown, esquema de frontmatter, plantillas, ADR, arquitectura, conocimiento, runbooks, proyectos, investigaciones con evidencia, handoffs temporales en `handoff/pending/`, scripts locales de runtime/validación y enlaces relativos.
- **Excluido:** bases de datos vectoriales, servicios nuevos, secretos, configuración específica de agentes dentro del paquete, configuración personal sin autorización, notas permanentes de sesión, borradores y promoción automática a Obsidian.

## Estado actual

**Observado:** 2026-12-22

El espacio de trabajo está rediseñado como sistema Markdown portable. La fuente canónica es `~/dotfiles/ai-rag/Documents/AI-RAG/`; el destino `~/Documents/AI-RAG` usa symlinks de Stow por archivo. La verificación independiente del 2026-12-22 confirmó que OpenCode `2.6.6` carga `AGENTS.md` también cuando se inicia en el destino `~/Documents/AI-RAG` (el symlink resuelve al archivo de la fuente) y que Hermes `1.0.0` sigue sin cargarlo allí y necesita la fuente canónica o el wrapper. Los wrappers se mantienen como vía uniforme para iniciar en la fuente y registrar runtime; la decisión de ADR-0001 no cambia.

La documentación se escribe en ubicaciones definitivas: `knowledge/`, `runbooks/`, `architecture/`, `decisions/ADR/` y `projects/`. No hay directorio permanente de sesiones ni de borradores. La investigación usa directorios bajo `research/active/<nombre>/` y las transferencias temporales usan `handoff/pending/`.

El runtime local vive en `~/.local/state/ai-rag/`, separado del frontmatter y del paquete Stow. Ambos wrappers registran inicio, fin, objetivo cuando existe y archivos modificados por instantánea; el antiguo plugin local de OpenCode fue retirado y no se modificó configuración personal. La captura es auxiliar y no incluye comandos, herramientas individuales ni salida completa. `scripts/session-track.py` finaliza y vincula documentos definitivos, crea handoffs solo en `handoff/pending/` y recupera sesiones sin inferir interrupciones por tiempo.

## Prueba integral (2026-12-22)

**Observado:** 2026-12-22

- **Recuperación y navegación:** se siguieron `INDEX.md`, `CONTEXT.md`, `RULES.md`, `CONVENTIONS.md` y los enlaces de proyecto, arquitectura, decisiones, conocimiento y runbook. Los seis documentos raíz y las plantillas resuelven sin inconsistencias de frontmatter ni enlaces rotos.
- **Clasificación:** la documentación de resultados quedó en este proyecto; los hechos de runtime en [knowledge/technical/ai-rag-runtime.md](../../../knowledge/technical/ai-rag-runtime.md), el procedimiento en [runbooks/maintenance/operar-sesiones-runtime.md](../../../runbooks/maintenance/operar-sesiones-runtime.md) y las decisiones en [decisions/ADR/](../../../decisions/README.md). No se crearon documentos de sesión ni borradores.
- **Runtime:** con `--state-dir` y `--root` temporales se probaron inicio, actividad, instantánea de archivos, vínculo con documento, creación de handoff en `handoff/pending/`, cierre, interrupción, revisión, recuperación y detección de cambios sin documentar. Los wrappers se probaron con ejecutables simulados para salida 0, código distinto de 0 y señal, y con OpenCode real en estado temporal. `recover` y `list` ya no crean directorios cuando el estado no existe.
- **Agentes:** OpenCode `2.6.6` y Hermes `1.0.0` se probaron en fuente y destino. La limitación de captura por herramienta de OpenCode se mantiene documentada; ambos wrappers capturan sesión e instantánea de archivos, no comandos individuales.
- **Integridad:** `validate.py` se amplió para comprobar directorios obligatorios, archivos temporales y consistencia Stow en ambos sentidos; se verificó que detecte frontmatter/ID duplicados, enlaces rotos, referencias eliminadas, huérfanos y permisos. Los scripts derivan la fuente canónica de su propia ubicación en lugar de una ruta fija de `$HOME`.
- **Correcciones:** documentación de carga de `AGENTS.md` en OpenCode actualizada; medición de contexto de Hermes actualizada; `recover`/`list` sin efectos de escritura; scripts portables respecto de la raíz del paquete.
- **Limitación runtime real:** `recover --strict` sobre `~/.local/state/ai-rag/` informa la sesión preexistente `rt-20261222T044815Z-d241d4` con estado `ACTIVE` y cambios sin documento. No se modificó porque la prueba debía aislar el estado real; queda pendiente de revisión humana.

## Arquitectura y decisiones

- [Arquitectura del espacio de trabajo](../../../architecture/system/workspace.md) y [flujo documental y de runtime](../../../architecture/workflows/documentation.md).
- [Runtime de sesiones](../../../knowledge/technical/ai-rag-runtime.md) y [runbook de operación](../../../runbooks/maintenance/operar-sesiones-runtime.md).
- [ADR-0001: Iniciar agentes desde la fuente canónica de Stow](../../../decisions/ADR/ADR-0001-iniciar-agentes-desde-fuente-stow.md).
- [ADR-0002: Estructura portable y runtime independiente de agentes](../../../decisions/ADR/ADR-0002-estructura-portable-ai-rag.md).
- Reglas y convenciones: [AGENTS.md](../../../AGENTS.md), [RULES.md](../../../RULES.md) y [CONVENTIONS.md](../../../CONVENTIONS.md).

## Próximos pasos

1. Revisar y confirmar los cambios de dotfiles cuando el usuario lo decida, sin `git add .` ni commits automáticos.
2. Usar los wrappers y documentar el próximo trabajo real en su ubicación definitiva; ejecutar `validate.py`, `check-docs.py --strict` y `session-track.py recover --strict`.
3. Evaluar con autorización explícita hooks globales de Hermes o captura adicional solo si una necesidad operativa concreta lo justifica; no reintroducir configuración de agentes en el paquete sin decisión.

## Tareas pendientes y preguntas abiertas

- La sincronización con Obsidian sigue siendo manual y revisada por humanos.
- La captura de ambos agentes es por sesión e instantánea, sin comandos ni herramientas individuales; la salida completa de comandos no se guarda.
- No hay contenido de carrera ni homelab todavía; sus áreas se crearán solo cuando exista información real.
- El estado de runtime previo en `~/.local/state/ai-rag/` contiene sesiones de fases anteriores; en particular `rt-20261222T044815Z-d241d4` sigue `ACTIVE` y sin documento vinculado. Revisar con `session-track.py list` y decidir su cierre con el usuario antes de limpiar; la prueba integral no lo alteró.

## Fuentes

- Inspección de la fuente canónica, Stow, scripts y estado de runtime realizada el 2026-12-22.
- `python3 scripts/validate.py`, `python3 scripts/check-docs.py --strict` y pruebas de runtime en estado temporal, 2026-12-22.
- Pruebas con `opencode run --archived --format json` (fuente, destino y control `/tmp`), `hermes prompt-size --json` y `hermes -z` (fuente y destino), 2026-12-22.
- [knowledge/technical/ai-rag-runtime.md](../../../knowledge/technical/ai-rag-runtime.md), 2026-12-22.
