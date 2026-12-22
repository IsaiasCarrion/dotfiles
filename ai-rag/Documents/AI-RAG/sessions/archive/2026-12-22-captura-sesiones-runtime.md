---
id: session-2026-12-22-004
title: "Captura de sesiones y estado de runtime"
type: session
status: VERIFIED
created: 2026-12-22
updated: 2026-12-22
project: ai-rag
tags:
  - ai-rag
  - sesiones
  - runtime
  - opencode
  - hermes
  - recuperacion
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
  - ../../research/ai-rag-session-capture.md
  - ../../projects/development/ai-rag.md
  - ../../handoff/2026-12-22-continuacion-captura-sesiones.md
  - ../../scripts/session-track.py
---

# Captura de sesiones y estado de runtime

## Identificación

- **ID de sesión:** `session-2026-12-22-004`
- **Fecha:** 2026-12-22
- **Proyecto:** `ai-rag`
- **Agente / herramienta:** OpenCode, Hermes y terminal
- **Objetivo:** auditar el ciclo de vida real de OpenCode y Hermes, implementar estado de runtime ligero, captura, finalización y recuperación, y validar con nueve pruebas controladas.

## Estado inicial

- **Entorno:** Linux / Omarchy; Python `3.14.10`; GNU Stow `2.4.1`; OpenCode `2.6.6`; Hermes Agent `1.0.0` (`2026.9.24`, revisión local `2e0157dd9307`).
- **Configuración existente:** espacio de trabajo con fuente canónica en `~/dotfiles/ai-rag/Documents/AI-RAG/` y destino Stow en `~/Documents/AI-RAG`; wrappers previos `opencode-ai-rag.sh` y `hermes-ai-rag.sh`; sin hooks globales configurados.
- **Condiciones de partida:** copia de seguridad en `~/backups/ai-rag-session-capture-20261222-013934/`; cambios de fases anteriores sin commit y `bash/.bashrc` preexistente sin tocar.

## Trabajo realizado

### Acciones

1. Auditoría de documentación y binarios de OpenCode y Hermes para confirmar eventos, ganchos, plugins y limitaciones reales.
2. Creación de `scripts/session-track.py` con estado JSON atómico, bloqueo, comandos de captura, finalización, listado y recuperación.
3. Creación del plugin local `.opencode/plugins/ai-rag-session.ts` para capturar acciones de herramientas y eventos de ejecución de OpenCode.
4. Actualización de `scripts/opencode-ai-rag.sh` y `scripts/hermes-ai-rag.sh` para registrar contexto, sesión, instantánea de archivos y cierre por evidencia.
5. Actualización de gobernanza, guías de agentes, scripts, índice, changelog y proyecto; creación del informe de investigación, este registro y el handoff de continuación.

### Comandos ejecutados

~~~bash
python3 -m py_compile scripts/session-track.py
/tmp/opencode/phase1-tests.sh
python3 scripts/new-session.py --title "Captura de sesiones y estado de runtime" \
  --slug captura-sesiones-runtime --project ai-rag --agent opencode \
  --objective "Implementar y probar captura confiable de sesiones y recuperación"
python3 scripts/new-handoff.py --title "Continuación de captura de sesiones" \
  --slug continuacion-captura-sesiones --project ai-rag --agent opencode \
  --objective "Revisar la implementación de captura de sesiones y continuar"
~~~

### Archivos creados o modificados

| Ruta | Cambio |
| --- | --- |
| `scripts/session-track.py` | Nuevo gestor de estado de runtime, finalización y recuperación |
| `.opencode/plugins/ai-rag-session.ts` | Nuevo plugin local de captura para OpenCode |
| `scripts/opencode-ai-rag.sh` | Contexto del plugin, marcador e instantánea de archivos |
| `scripts/hermes-ai-rag.sh` | Sesión de runtime, objetivo, instantánea y cierre por código/señal |
| `AGENTS.md`, `RULES.md`, `CONTEXT.md`, `CONVENTIONS.md` | Reglas de estado de runtime, captura y finalización |
| `agents/opencode.md`, `agents/hermes.md` | Capacidades y limitaciones verificadas de captura |
| `scripts/README.md`, `sessions/README.md`, `research/README.md` | Documentación de nuevas herramientas e informe |
| `research/ai-rag-session-capture.md` | Informe de auditoría, diseño y pruebas |
| `projects/development/ai-rag.md`, `INDEX.md`, `CHANGELOG.md` | Estado del proyecto y descubribilidad |
| `sessions/archive/2026-12-22-captura-sesiones-runtime.md` | Este registro |
| `handoff/2026-12-22-continuacion-captura-sesiones.md` | Handoff operativo de continuación |

### Servicios y configuración afectados

- Ninguno global: no se modificaron `~/.config/opencode/`, `~/.hermes/config.yaml`, `~/.hermes/SOUL.md` ni hooks globales.
- Se creó estado local de runtime en `~/.local/state/ai-rag/` durante las pruebas y el uso normal.

## Resultados

### Operaciones exitosas

- Las nueve pruebas controladas pasaron en copias temporales y con estados temporales bajo `/tmp/opencode/phase1-tests/`.
- Se verificó captura real de OpenCode con el modelo local `ollama/qwen3.5:9b`: comandos de shell, escritura con herramienta `write`, estados de ejecución y ausencia de documentación obligatoria en lectura.
- Se verificó captura real de Hermes mediante wrapper: objetivo, instantánea de archivo modificado y estado final `COMPLETED`.
- Se verificó recuperación sin inferir `INTERRUPTED` por tiempo y generación válida de sesión y handoff en copia temporal.

### Operaciones fallidas

- La primera versión de la prueba 6 esperaba el ID `session-2026-12-22-002`, pero el espacio de trabajo ya tenía hasta `003`; se corrigió la expectativa a `004` y se repitió la suite completa con éxito.
- El plugin registraba una acción de ciclo de vida redundante en cada llamada a herramienta; se corrigió usando `start` idempotente por `agent-session-id`.

### Pruebas y validación

| Verificación | Comando | Resultado |
| --- | --- | --- |
| Sintaxis Python | `python3 -m py_compile scripts/session-track.py` | Correcto |
| Suite controlada 1–9 | `/tmp/opencode/phase1-tests.sh` | `ALL TESTS PASSED` |
| Validación temporal de documentos generados | `python3 scripts/validate.py` en copia temporal | `PASS: all checks succeeded` |
| Secciones y marcadores | `python3 scripts/check-docs.py --strict` en copia temporal | `OK` |
| Recuperación temporal | `python3 scripts/session-track.py recover --strict` en copia temporal | `OK` |
| Validación final del espacio | `python3 scripts/validate.py` y `python3 scripts/check-docs.py --strict` | 53 archivos Markdown, 13 IDs, 1323 comprobaciones, `PASS`; `check-docs --strict` OK; sin symlinks rotos; `stow -n` sin enlaces pendientes |

### Evidencia de verificación

```text
Prueba 1: runtime COMPLETED, acción command capturada, documentation_required false
Prueba 2: Hermes COMPLETED, modified_files ["hermes-nota.txt"], documentation_required true
Prueba 3: INTERRUPTED, exit_code 130, interruption_reason "proceso terminado por señal 2"
Prueba 4: mismo agent-session-id reutilizó runtime; ID distinto creó segunda sesión
Prueba 5: recover --strict código 1; aviso de no declarar interrupción por tiempo; NEEDS_REVIEW bajo --mark-needs-review
Prueba 6: session-2026-12-22-004 y handoff-2026-12-22-002; validate y check-docs correctos
Prueba 7: handoff de Hermes vinculado a la sesión de OpenCode
Prueba 8: proyecto por defecto general; slug inválido rechazado
Prueba 9: shell ls sin cambios; documentation_required false; recover sin hallazgos
```

## Decisiones

| Decisión | Justificación | Alternativas consideradas |
| --- | --- | --- |
| Estado de runtime en `~/.local/state/ai-rag/` | Separación de documentos Stow, estado local por máquina y pruebas aislables con `AI_RAG_STATE_DIR` | Guardar JSON junto a documentos (se descartó por versionado y mezcla con frontmatter) |
| Plugin local de OpenCode en `.opencode/plugins/` | Único mecanismo de captura por herramienta verificado sin tocar configuración global | Hook global o parsear base de datos de OpenCode (descartados) |
| Captura de Hermes limitada al wrapper | Los plugins de proyecto no se cargan y los hooks globales requieren consentimiento | Editar `~/.hermes/config.yaml` (no autorizado en esta fase) |
| `recover` no infiere interrupción por tiempo | Evitar falsos positivos y declarar solo evidencia explícita | Marcar INTERRUPTED por inactividad (descartado) |
| Documento Markdown perezoso | Evitar documentación innecesaria en tareas de solo lectura | Crear sesión Markdown siempre (descartado) |

## Problemas

| Problema | Causa raíz | Solución o estado |
| --- | --- | --- |
| El servidor persistente de OpenCode no hereda variables del wrapper | Servidor compartido entre invocaciones | `context.json` leído por el plugin; documentado como limitación |
| Hermes no captura acciones por herramienta | Plugins de proyecto no cargados; sin hooks globales autorizados | Captura de sesión e instantánea desde wrapper; limitación declarada |
| Colisión aparente de ID en prueba 6 | El espacio ya tenía sesiones 001–003 | Expectativa corregida a 004 y prueba repetida |

## Estado final

- **Estado actual:** implementado, probado y documentado; cambios de `~/dotfiles` sin commit.
- **Funcionando:** estado de runtime, plugin de OpenCode, captura por wrapper de Hermes, finalización y recuperación.
- **No funcionando / no resuelto:** captura de Hermes por herramienta y salida completa de comandos en OpenCode; requieren hooks globales o extensión futura.
- **Tareas pendientes:** revisar el diff de dotfiles y decidir si se autorizan hooks globales de Hermes para captura por herramienta.

## Suposiciones

- Las pruebas con modelo local `ollama/qwen3.5:9b` representan el comportamiento normal de las herramientas en este entorno; no se probaron proveedores remotos.

## Handoff

- **Próximos pasos recomendados:** revisar los cambios sin commit, confirmar el handoff de continuación y decidir si se autorizan hooks globales de Hermes para captura por herramienta.
- **Handoff operativo:** [handoff/2026-12-22-continuacion-captura-sesiones.md](../../handoff/2026-12-22-continuacion-captura-sesiones.md)
- **Archivos relevantes:** [AGENTS.md](../../AGENTS.md), [scripts/session-track.py](../../scripts/session-track.py), [.opencode/plugins/ai-rag-session.ts](../../.opencode/plugins/ai-rag-session.ts), [research/ai-rag-session-capture.md](../../research/ai-rag-session-capture.md).
- **Dependencias:** Python estándar, Bash, OpenCode y Hermes instalados; sin dependencias nuevas.
- **Información necesaria para continuar:** leer el informe de investigación y el handoff; no ejecutar `git add .` ni commits automáticos.

## Fuentes

- `scripts/session-track.py`, `scripts/opencode-ai-rag.sh`, `scripts/hermes-ai-rag.sh` y `.opencode/plugins/ai-rag-session.ts`, 2026-12-22.
- `/tmp/opencode/phase1-tests.sh` y `/tmp/opencode/phase1-tests.log`, ejecutados el 2026-12-22.
- `python3 scripts/validate.py`, `python3 scripts/check-docs.py --strict`, `find ~/Documents/AI-RAG -xtype l` y `cd ~/dotfiles && stow -n -v ai-rag`, 2026-12-22.
- [research/ai-rag-session-capture.md](../../research/ai-rag-session-capture.md), 2026-12-22.
