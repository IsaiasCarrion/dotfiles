---
id: session-2026-12-22-003
title: "Flujo operativo multiagente de AI-RAG"
type: session
status: VERIFIED
created: 2026-12-22
updated: 2026-12-22
project: ai-rag
tags:
  - ai-rag
  - operacion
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
  - ../../handoff/2026-12-22-flujo-operativo-multiagente.md
---

# Flujo operativo multiagente de AI-RAG

## Identificación

- **ID de sesión:** `session-2026-12-22-003`
- **Fecha:** 2026-12-22
- **Proyecto:** `ai-rag`
- **Agente / herramienta:** OpenCode y Hermes con terminal
- **Objetivo:** Auditar la integración real de OpenCode y Hermes, implementar el flujo operativo, la automatización segura y los handoffs entre agentes.

## Estado inicial

- **Entorno:** Linux/Omarchy, `~` = `/home/xizzy`; OpenCode `2.6.6`; Hermes `1.0.0`; modelo local Ollama `qwen3.5:9b`.
- **Configuración existente:** 44 archivos Markdown, 5 ID y 817 comprobaciones aprobadas antes de esta etapa; fuente canónica `~/dotfiles/ai-rag/Documents/AI-RAG/`; destino con symlinks por archivo; configuración global de agentes sin modificar.
- **Condiciones de partida:** La documentación de agentes suponía que iniciar en `~/Documents/AI-RAG` cargaba `AGENTS.md`; faltaban protocolo operativo, niveles de documentación, scripts de sesión/handoff y handoffs entre agentes.

## Trabajo realizado

### Acciones

1. Inspeccioné documentos de gobernanza y configuraciones reales de OpenCode y Hermes.
2. Verifiqué experimentalmente la carga de instrucciones en el destino y en la fuente canónica.
3. Documenté el protocolo común y los tres niveles de documentación.
4. Implementé plantilla y scripts de sesión, handoff, recordatorio y wrappers de inicio.
5. Creé el documento de proyecto AI-RAG, el ADR-0001, el informe operativo, el registro de sesión y el handoff.
6. Ejecuté pruebas controladas con ambos agentes, scripts, Stow y el validador.

### Comandos ejecutados

Prueba de carga y recuperación con OpenCode:

```bash
cd ~/Documents/AI-RAG
scripts/opencode-ai-rag.sh run --model ollama/qwen3.5:9b \
  "Lee INDEX.md y research/ai-rag-workspace-audit-recovery.md ..."
```

**Resultado:** OpenCode leyó ambos archivos y respondió con sus títulos H1 exactos.

Prueba de creación de sesión con OpenCode en copia temporal:

```bash
scripts/opencode-ai-rag.sh run --auto --model ollama/qwen3.5:9b \
  "Usa bash para ejecutar scripts/new-session.py --root /tmp/opencode/ai-rag-opencode-test ..."
```

**Resultado:** OpenCode ejecutó el script y creó `session-2026-12-22-004` en la copia temporal.

Prueba de recuperación con Hermes:

```bash
scripts/hermes-ai-rag.sh -z \
  "Lee INDEX.md, AGENTS.md y la sesión creada por OpenCode ..."
```

**Resultado:** Hermes enumeró `INDEX.md, CONTEXT.md, RULES.md, CONVENTIONS.md` y devolvió el ID y título de la sesión de OpenCode.

Prueba de handoff:

```bash
scripts/opencode-ai-rag.sh run --auto --model ollama/qwen3.5:9b \
  "Usa bash para ejecutar scripts/new-handoff.py --root /tmp/opencode/ai-rag-opencode-test ..."
```

**Resultado:** OpenCode creó el handoff temporal `handoff-2026-12-22-002`; Hermes leyó el handoff operativo del espacio y respondió con proyecto, objetivo y próxima acción.

Prueba del validador con errores intencionales:

```bash
python3 /tmp/opencode/ai-rag-validator-test/scripts/validate.py /tmp/opencode/ai-rag-validator-test
```

**Resultado:** el validador falló explícitamente y reportó ID duplicado, estado inválido, ruta `related` inexistente y enlaces rotos.

### Archivos creados o modificados

| Ruta | Cambio |
| --- | --- |
| `AGENTS.md`, `RULES.md`, `CONTEXT.md`, `CONVENTIONS.md`, `INDEX.md`, `CHANGELOG.md` | Protocolo, niveles, integración real y navegación actualizados |
| `agents/opencode.md`, `agents/hermes.md` | Guías corregidas con comportamiento verificado |
| `templates/handoff.md`, `templates/README.md` | Plantilla y referencia de handoff operativo |
| `scripts/new-session.py`, `scripts/new-handoff.py`, `scripts/check-docs.py`, `scripts/opencode-ai-rag.sh`, `scripts/hermes-ai-rag.sh`, `scripts/README.md` | Automatización local y documentación |
| `projects/development/ai-rag.md` | Documento de proyecto creado |
| `decisions/ADR-0001-iniciar-agentes-desde-fuente-stow.md` | ADR creado |
| `research/ai-rag-operational-workflow.md` | Informe operativo creado |
| `handoff/2026-12-22-flujo-operativo-multiagente.md` | Handoff operativo creado y completado |
| `handoff/README.md`, `sessions/README.md`, `projects/development/README.md`, `decisions/README.md`, `research/README.md` | Navegación actualizada |
| `sessions/active/2026-12-22-flujo-operativo-multiagente.md` | Sesión creada y completada; se archiva al finalizar |

### Servicios y configuración afectados

- Ninguno. No se modificaron configuraciones globales de OpenCode, Hermes, shell ni servicios; los archivos nuevos se aplicaron con Stow desde `~/dotfiles`.

## Resultados

### Operaciones exitosas

- Auditoría de carga de instrucciones completada para OpenCode y Hermes.
- Protocolo operativo común, niveles de documentación y handoffs entre agentes implementados.
- Scripts nuevos probados en copia temporal y en la fuente canónica.
- Pruebas de ambos agentes y del validador ejecutadas con evidencia real.

### Operaciones fallidas

- Ninguna operación del espacio de trabajo requirió recuperación en esta etapa.

### Pruebas y validación

| Verificación | Comando | Resultado |
| --- | --- | --- |
| OpenCode carga AI-RAG y recupera documentos | `scripts/opencode-ai-rag.sh run ...` | PASS — títulos H1 exactos leídos |
| OpenCode crea sesión de prueba | `scripts/opencode-ai-rag.sh run --auto ... new-session.py` | PASS — `session-2026-12-22-004` temporal |
| Hermes carga las mismas instrucciones y recupera la sesión | `scripts/hermes-ai-rag.sh -z ...` | PASS — archivos y sesión correctos |
| OpenCode genera handoff y Hermes continúa | scripts en copia temporal + lectura de Hermes | PASS — handoff temporal y respuesta con proyecto/objetivo/próxima acción |
| Validador detecta errores intencionales | `python3 scripts/validate.py <copia-temporal>` | PASS — falló con 3 errores esperados |
| Validación final del espacio | `python3 scripts/validate.py` | PASS — 50 archivos Markdown, 10 ID, 1141 comprobaciones |
| Recordatorio de documentación incompleta | `python3 scripts/check-docs.py --strict` | PASS — sin avisos |

### Evidencia de verificación

```text
OpenCode: # AI-RAG — Índice de conocimiento
OpenCode: # Informe de auditoría, recuperación e implementación del espacio de trabajo AI-RAG
Hermes: 1) INDEX.md, CONTEXT.md, RULES.md, CONVENTIONS.md; 2) ID: session-2026-12-22-004, Title: "Sesión creada por OpenCode".
Validador temporal: FAILED (3 errors), incluyendo duplicate id, invalid status y broken Markdown link.
Workspace: /home/xizzy/Documents/AI-RAG
Markdown files checked: 50
Document IDs checked: 10
Checks run: 1141
PASS: all checks succeeded
OK: sesiones activas y handoffs abiertos tienen las secciones obligatorias.
```

## Decisiones

| Decisión | Justificación | Alternativas consideradas |
| --- | --- | --- |
| Iniciar agentes desde la fuente canónica con wrappers | Evita modificar configuraciones globales y carga realmente `AGENTS.md` | Editar configuración global o duplicar archivos (rechazadas) |
| Usar tres niveles objetivos de documentación | Evita sesiones innecesarias sin perder trazabilidad técnica | Documentar todo (excesivo) o no documentar trabajo técnico (sin trazabilidad) |
| Implementar scripts Python estándar y Bash | Fiabilidad, bajo consumo, sin dependencias ni servicios nuevos | Plugins/hooks globales o base de datos (más mantenimiento y autorización) |
| Separar handoffs operativos de `TO-REVIEW.md` | La revisión humana y la continuidad entre agentes tienen propósitos distintos | Mezclar ambos en la cola humana (confuso y bloqueante) |

## Problemas

| Problema | Causa raíz | Solución o estado |
| --- | --- | --- |
| OpenCode/Hermes no cargan `AGENTS.md` en `~/Documents/AI-RAG` | Los symlinks de Stow resuelven fuera del directorio de trabajo | Wrappers y documentación de iniciar en la fuente canónica; verificado |
| No hay hooks globales activos | OpenCode requiere plugin y Hermes requiere editar configuración global con consentimiento | Documentado como limitación; no se modificó configuración global |

## Estado final

- **Estado actual:** Flujo operativo implementado, documentado y validado; sesión archivada y handoff disponible para continuación.
- **Funcionando:** Wrappers, scripts de sesión/handoff, recordatorio, validador, protocolo y recuperación entre agentes.
- **No funcionando / no resuelto:** Hooks globales no activados por restricción de configuración global; sincronización con Obsidian manual.
- **Tareas pendientes:** Revisar y confirmar cambios de dotfiles cuando el usuario lo decida; evaluar hooks/plugins solo con autorización explícita.

## Suposiciones

- El modelo local Ollama `qwen3.5:9b` es representativo para probar la carga de instrucciones y el acceso a archivos; las pruebas no dependen de un proveedor externo.

## Handoff

- **Próximos pasos recomendados:** Revisar `handoff/2026-12-22-flujo-operativo-multiagente.md`, revisar el diff de dotfiles y usar los wrappers en el próximo trabajo.
- **Archivos relevantes:** [INDEX.md](../../INDEX.md), [AGENTS.md](../../AGENTS.md), [research/ai-rag-operational-workflow.md](../../research/ai-rag-operational-workflow.md), [handoff/2026-12-22-flujo-operativo-multiagente.md](../../handoff/2026-12-22-flujo-operativo-multiagente.md).
- **Dependencias:** GNU Stow, Python 3 con PyYAML, OpenCode, Hermes y Ollama local para las pruebas.
- **Información necesaria para continuar:** Editar siempre la fuente de Stow, aplicar Stow desde `~/dotfiles`, nunca usar `stow --adopt` ni `git add .`, y ejecutar `scripts/validate.py` y `scripts/check-docs.py`.

## Fuentes

- Comandos y salidas registrados en esta sesión el 2026-12-22.
- [research/ai-rag-operational-workflow.md](../../research/ai-rag-operational-workflow.md), [agents/opencode.md](../../agents/opencode.md) y [agents/hermes.md](../../agents/hermes.md).
- [scripts/validate.py](../../scripts/validate.py) y [scripts/check-docs.py](../../scripts/check-docs.py).
