---
id: research-ai-rag-session-capture
title: "Captura confiable de sesiones y estado de runtime en AI-RAG"
type: research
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
source:
  - path: ../scripts/session-track.py
  - path: ../scripts/opencode-ai-rag.sh
  - path: ../scripts/hermes-ai-rag.sh
  - path: ../.opencode/plugins/ai-rag-session.ts
related:
  - ../INDEX.md
  - ../AGENTS.md
  - ../RULES.md
  - ../CONVENTIONS.md
  - ../projects/development/ai-rag.md
  - ai-rag-operational-workflow.md
  - ../scripts/README.md
  - ../agents/opencode.md
  - ../agents/hermes.md
  - ../sessions/archive/2026-12-22-captura-sesiones-runtime.md
  - ../handoff/2026-12-22-continuacion-captura-sesiones.md
confidence: high
---

# Captura confiable de sesiones y estado de runtime en AI-RAG

## Objetivo

Auditar el ciclo de vida real de OpenCode y Hermes, diseñar un estado de runtime ligero y separado de los documentos Markdown, implementar captura, finalización y recuperación sin hooks globales, y verificar el comportamiento con nueve pruebas controladas en directorios temporales.

## Línea base auditada

**Observado:** 2026-12-22

| Componente | Versión o estado verificado |
| --- | --- |
| OpenCode | `2.6.6`; servidor persistente y sesiones en `~/.local/share/opencode/opencode.db` |
| Hermes Agent | `1.0.0` (`2026.9.24`, revisión local `2e0157dd9307`); sesiones en `~/.hermes/state.db` |
| Python | `3.14.10` en el host; Hermes reporta `3.14.9` y OpenAI SDK `2.54.0` |
| GNU Stow | `2.4.1`; paquete `ai-rag` con `--no-folding` |
| Hooks globales | Sin hooks de shell configurados en `~/.hermes/config.yaml`; `~/.config/opencode/` sin cambios |
| Copia de seguridad previa | `~/backups/ai-rag-session-capture-20261222-013934/` |

La línea base confirmó que ambos agentes ignoran el `AGENTS.md` del destino con symlinks de Stow y lo cargan desde la fuente canónica o mediante los wrappers existentes. Esta fase no reemplaza ese mecanismo.

## Capacidades reales de ciclo de vida

### OpenCode

| Capacidad | Evidencia observada | Uso en esta fase |
| --- | --- | --- |
| Plugin local de proyecto | `.opencode/plugins/*.ts` cargado con `opencode run` en el directorio del proyecto | Plugin `.opencode/plugins/ai-rag-session.ts` |
| Ganchos de herramientas | `ctx.tool.hook("execute.before"/"execute.after", ...)` recibe `sessionID`, `tool`, `input`, `status`, `result` | Captura comandos de shell y escrituras/ediciones |
| Suscripción a eventos | `ctx.event.subscribe({ signal })` entrega eventos tipados del servidor | Detecta inicio, éxito, interrupción, fallo y error de sesión |
| Eventos de ejecución | Observados/probados en binario y SDK: `session.execution.started/succeeded/interrupted/failed`, `session.tool.*`, `session.error` | Cierre automático del estado de runtime |
| Entorno del plugin | El servidor persistente no hereda `AI_RAG_RUNTIME_ID` de cada invocación | `context.json` escrito por el wrapper y leído por el plugin |
| Captura de salida completa | No implementada; solo se registran comando resumido y estado | Limitación declarada |

### Hermes

| Capacidad | Evidencia observada | Uso en esta fase |
| --- | --- | --- |
| Hooks de shell y plugins de usuario | Documentados en `~/.hermes/hermes-agent/website/docs/`; requieren `~/.hermes/config.yaml` o `~/.hermes/plugins/` | No activados; no se tocó configuración global |
| Plugins de proyecto | La documentación instalada indica que el gateway ignora `.hermes/plugins/` del proyecto | No disponible como captura automática de proyecto |
| Sesión e instantánea desde wrapper | `scripts/hermes-ai-rag.sh` controla inicio, salida, señal y archivos modificados por `mtime` | Captura de sesión, objetivo y archivos modificados |
| Acciones por herramienta | Requerirían hooks/plugins globales no instalados | No capturadas; se documentan manualmente |

## Arquitectura implementada

### Estado de runtime

- Directorio por defecto: `~/.local/state/ai-rag/` (`AI_RAG_STATE_DIR` o `--state-dir` para pruebas). Es estado local de la máquina y no se versiona ni se mezcla con Stow.
- `sessions/<runtime-id>.json`: un archivo JSON atómico por sesión de runtime con bloqueo `state.lock`. El ID es `rt-YYYYMMDDTHHMMSSZ-<sufijo>` y es distinto del ID canónico `session-YYYY-MM-DD-NNN`.
- `context.json`: proyecto y directorio de estado compartidos entre wrapper y plugin de OpenCode.
- `markers/`: marcadores temporales usados por los wrappers para detectar archivos modificados durante la sesión.

Estados de runtime: `ACTIVE`, `COMPLETED`, `INTERRUPTED` y `NEEDS_REVIEW`. Son independientes del `status` de frontmatter del documento Markdown (`VERIFIED`, `ASSUMED`, `PROPOSED`, `PENDING`, `OBSOLETE`). El estado de runtime no se usa para aprobar ni promover conocimiento.

### Componentes

| Componente | Responsabilidad |
| --- | --- |
| `scripts/session-track.py` | Iniciar o reutilizar sesión por `--agent-session-id`, registrar actividades, capturar instantánea de archivos, finalizar, vincular documentos, listar, mostrar y recuperar |
| `.opencode/plugins/ai-rag-session.ts` | Captura acciones de herramientas y eventos de ejecución de OpenCode; falla en abierto para no romper la sesión |
| `scripts/opencode-ai-rag.sh` | Escribe contexto, ejecuta OpenCode y complementa con instantánea de archivos |
| `scripts/hermes-ai-rag.sh` | Crea runtime, captura objetivo de `-z`, registra instantánea y cierra según código de salida o señal |

La documentación Markdown es perezosa: el trabajo trivial o de solo lectura termina con `documentation_required: false` y `finalization_status: not_required`. `finalize --create-doc` y `--create-handoff` solo crean documentos cuando se invocan para trabajo significativo; los documentos generados nacen con `status: PENDING` y requieren revisión antes de cerrar.

### Estrategia de recuperación

`python3 scripts/session-track.py recover --strict` informa:

1. Sesiones `ACTIVE` sin actividad reciente según `--stale-hours`; no las declara interrumpidas automáticamente.
2. Sesiones `INTERRUPTED` con motivo explícito (señal o comando `interrupt`).
3. Sesiones `NEEDS_REVIEW`.
4. Cambios registrados sin documento de sesión vinculado.
5. Documentos vinculados inexistentes.
6. Handoffs operativos abiertos con secciones faltantes o marcadores de plantilla.

Sin `--mark-needs-review` es de solo lectura. Con `--mark-needs-review`, una sesión inactiva se marca `NEEDS_REVIEW`, nunca `INTERRUPTED` por tiempo. Los wrappers solo usan `INTERRUPTED` ante señal explícita y `NEEDS_REVIEW` ante código de salida no cero no explicado.

## Pruebas controladas 1–9

Ejecutadas el 2026-12-22 con `/tmp/opencode/phase1-tests.sh`, estados y copias de trabajo temporales bajo `/tmp/opencode/phase1-tests/`, sin modificar documentos ni sesiones existentes. Los estados temporales usaron `AI_RAG_STATE_DIR`; las copias de trabajo usaron `--root` y `--no-stow`.

| # | Prueba | Resultado verificado |
| --- | --- | --- |
| 1 | OpenCode normal con comando de shell | Wrapper ejecutó OpenCode; runtime `COMPLETED`, acción `command` capturada, `documentation_required: false` |
| 2 | Hermes normal con escritura en copia temporal | Wrapper registró `hermes-nota.txt` por instantánea, `COMPLETED`, `documentation_required: true`, `finalization_status: pending` |
| 3 | Sesión interrumpida | `interrupt --exit-code 130 --reason "proceso terminado por señal 2"` dejó `INTERRUPTED` con `ended_at`, motivo y documento pendiente |
| 4 | Creación duplicada | Dos `start` con el mismo `--agent-session-id` devolvieron el mismo runtime y un solo archivo; un ID distinto creó otra sesión |
| 5 | Recuperación de sesión incompleta | Con actividad simulada de 2026-12-20, `recover --stale-hours 24 --strict` devolvió código 1, avisó que no se declara interrumpida y detectó cambios sin documento; `--mark-needs-review` la pasó a `NEEDS_REVIEW` |
| 6 | Generación de documento y handoff | `finalize --create-doc --create-handoff` creó `session-2026-12-22-004` y `handoff-2026-12-22-002` en la copia temporal; `validate.py`, `check-docs.py --strict` y `recover --strict` pasaron |
| 7 | Recuperación entre agentes | Sesión Hermes finalizada generó handoff; sesión OpenCode posterior vinculó el mismo handoff en el mismo estado de runtime |
| 8 | Sesión sin proyecto | Sin `--project` usó `general`; un slug con mayúsculas/espacios fue rechazado |
| 9 | Tarea de solo lectura con shell | `ls -la` no marcó cambios ni exigió documento; `COMPLETED`, `finalization_status: not_required`, `recover --strict` sin hallazgos |

Evidencia adicional de captura de escritura: una prueba previa en copia temporal con la herramienta `write` de OpenCode registró `nota.txt` en `actions` y `modified_files`, con `possible_change: true` y `documentation_required: true`.

## Implementado, probado, parcial y no disponible

### Implementado

- Estado de runtime local atómico y separado del frontmatter.
- `scripts/session-track.py` con comandos `context`, `start`, `activity`, `record-files`, `set-doc`, `set-handoff`, `complete`, `interrupt`, `needs-review`, `finalize`, `show`, `list` y `recover`.
- Plugin local de OpenCode `.opencode/plugins/ai-rag-session.ts`.
- Integración de ambos wrappers con captura y cierre por evidencia.
- Instrucciones y documentación actualizadas en español.

### Probado

- Las nueve pruebas controladas anteriores, incluyendo OpenCode y Hermes reales con modelo local `ollama/qwen3.5:9b`.
- Validación temporal de documentos generados, handoffs y recuperación.
- Deduplicación por identificador de sesión de agente y rechazo de proyecto inválido.

### Parcialmente soportado

- La captura de OpenCode registra comando resumido, herramienta y estado; no transcribe la salida completa ni captura todas las decisiones. Las mutaciones por shell usan heurística y la instantánea del wrapper.
- Hermes captura inicio, fin y archivos modificados por instantánea, sin acciones por herramienta ni ID de sesión de Hermes, porque sus plugins de proyecto no se cargan y no se instalaron hooks globales.
- La creación automática de documentos Markdown no ocurre al salir del agente: requiere `finalize` explícito del agente o de un humano; `recover` informa cambios sin documentar.

### No disponible en esta fase

- Hooks de shell o plugins de usuario de Hermes activos.
- Modificación de configuración global de OpenCode o Hermes.
- Captura de conversaciones completas, tokens o bases de datos de agentes dentro de la fuente Markdown.
- Sincronización automática con Obsidian o promoción automática de conocimiento.

## Limitaciones y mantenimiento

- El plugin de OpenCode se apoya en eventos y ganchos de la versión `2.6.6`; una actualización mayor debe revalidar nombres de eventos y forma de los datos.
- El servidor persistente de OpenCode comparte plugins y contexto entre invocaciones; `context.json` reduce el problema de entorno, pero conviene ejecutar pruebas con `AI_RAG_STATE_DIR` temporal.
- Si se mueve un documento de `sessions/active/` a `sessions/archive/`, actualiza el vínculo del runtime con `scripts/session-track.py set-doc` para que `recover` no lo reporte como inexistente.
- La redacción de secretos es básica (patrones comunes); nunca deben introducirse secretos reales en actividades ni documentos.

## Validación final

Resultados de los comandos ejecutados al cierre de esta fase:

```text
python3 scripts/validate.py
Workspace: /home/xizzy/Documents/AI-RAG
Markdown files checked: 53
Document IDs checked: 13
Checks run: 1323
PASS: all checks succeeded

python3 scripts/check-docs.py --strict
OK: sesiones activas y handoffs abiertos tienen las secciones obligatorias.

find ~/Documents/AI-RAG -xtype l
(sin salida; 0 symlinks rotos)

cd ~/dotfiles && stow -n -v ai-rag
WARNING: in simulation mode so not modifying filesystem.
(sin enlaces pendientes)
```

## Fuentes

- `opencode --version`, `opencode --help` y eventos del SDK en `~/.cache/opencode/npm/@tarquinen/opencode-dcp@3.2.0/.../types.gen.d.ts`, 2026-12-22.
- `/tmp/opencode/opencode-server.txt` (documentación de plugins y eventos de OpenCode V2), 2026-12-22.
- `~/.hermes/hermes-agent/website/docs/user-guide/features/hooks.md` y `plugins.md`, 2026-12-22.
- Pruebas controladas en `/tmp/opencode/phase1-tests.sh` y `/tmp/opencode/phase1-tests.log`, 2026-12-22.
- `scripts/session-track.py`, `.opencode/plugins/ai-rag-session.ts`, `scripts/opencode-ai-rag.sh` y `scripts/hermes-ai-rag.sh`, 2026-12-22.
- [research/ai-rag-operational-workflow.md](ai-rag-operational-workflow.md) y [ADR-0001](../decisions/ADR-0001-iniciar-agentes-desde-fuente-stow.md), 2026-12-22.
