---
id: knowledge-opencode-integration
title: "Integración con OpenCode"
type: knowledge
status: VERIFIED
created: 2026-12-22
updated: 2026-12-22
project: ai-rag
tags:
  - opencode
  - integracion-agentes
tools:
  - opencode
confidence: high
related:
  - ../AGENTS.md
  - ../INDEX.md
  - hermes.md
  - ../scripts/opencode-ai-rag.sh
  - ../scripts/session-track.py
  - ../research/ai-rag-session-capture.md
---

# Integración con OpenCode

## Resumen

OpenCode `2.6.6` carga las instrucciones compartidas solo si el directorio de trabajo es la fuente canónica `~/dotfiles/ai-rag/Documents/AI-RAG/`. Iniciado en el destino `~/Documents/AI-RAG`, el `AGENTS.md` del espacio de trabajo es un symlink que resuelve fuera del directorio y OpenCode no lo incorpora al contexto; el agente puede leer documentos con sus herramientas, pero no recibe el protocolo automáticamente. Usa el wrapper [scripts/opencode-ai-rag.sh](../scripts/opencode-ai-rag.sh) o inicia OpenCode dentro de la fuente canónica.

## Qué carga automáticamente

- `~/.config/opencode/AGENTS.md` (reglas globales Ponytail Lite), siempre.
- `AGENTS.md` del directorio de trabajo y de sus ancestros dentro del proyecto, cuando el archivo regular está dentro del alcance del espacio de trabajo.
- Los documentos enumerados en la configuración `instructions` existente.
- Los archivos de configuración `opencode.json`/`opencode.jsonc` globales y del proyecto.

Comprobación realizada el 2026-12-22: con `cwd` en la fuente canónica, OpenCode cargó el `AGENTS.md` del espacio de trabajo y respondió con el contenido correcto; con `cwd` en el destino, la sesión registró únicamente las instrucciones globales. El wrapper cambia al directorio fuente antes de ejecutar `opencode` y conserva todos los argumentos.

## Inicio correcto

```bash
~/Documents/AI-RAG/scripts/opencode-ai-rag.sh
```

O, de forma equivalente:

```bash
cd ~/dotfiles/ai-rag/Documents/AI-RAG
opencode
```

El wrapper sirve tanto para el modo interactivo como para `run`, por ejemplo:

```bash
~/Documents/AI-RAG/scripts/opencode-ai-rag.sh run --model ollama/qwen3.5:9b \
  "Lee INDEX.md y responde con el título del espacio de trabajo."
```

## Qué debe consultar explícitamente

Aunque `AGENTS.md` se cargue, el agente debe leer [INDEX.md](../INDEX.md), [CONTEXT.md](../CONTEXT.md), [RULES.md](../RULES.md), [CONVENTIONS.md](../CONVENTIONS.md) y los documentos relevantes de proyecto, arquitectura, decisiones, conocimiento, runbooks, investigación y sesiones. La búsqueda es determinista con `rg`; no hay base vectorial.

## Captura de sesión, hooks y finalización

- El plugin local `.opencode/plugins/ai-rag-session.ts` se carga automáticamente al iniciar OpenCode en la fuente canónica (o mediante el wrapper). Usa `ctx.tool.hook("execute.after", ...)` y `ctx.event.subscribe(...)` para registrar en `~/.local/state/ai-rag/sessions/` las acciones técnicas: comandos de shell, escrituras/ediciones de archivos y errores de herramientas.
- Eventos observados y usados: `session.execution.started`, `session.execution.succeeded`, `session.execution.interrupted`, `session.execution.failed`, `session.error` y ganchos de herramientas con `sessionID`, `tool`, `input`, `status` y `result`. El plugin es fail-open: si falla la captura no interrumpe la sesión.
- El servidor persistente de OpenCode no hereda el entorno de cada invocación del wrapper; por eso el wrapper escribe `~/.local/state/ai-rag/context.json` y el plugin lo consulta para conocer el estado y el proyecto.
- La captura no guarda la salida completa de comandos ni crea por sí sola el documento Markdown. El wrapper complementa la captura con una instantánea de archivos modificados del espacio de trabajo. Al cerrar trabajo significativo, el agente usa `scripts/session-track.py finalize` para crear o vincular sesión y handoff, y `scripts/check-docs.py --strict` / `scripts/validate.py`.
- OpenCode guarda además su historial privado en `~/.local/share/opencode/opencode.db`; ese historial no es la memoria compartida y no se sincroniza con el espacio de trabajo.
- No se modificó la configuración global `~/.config/opencode/`; el plugin vive dentro del espacio de trabajo y se gestiona con Stow.

## Limitaciones verificadas

- Iniciar en `~/Documents/AI-RAG` no carga el `AGENTS.md` del proyecto por la resolución de symlinks de Stow; el wrapper o `cd` a la fuente canónica es obligatorio.
- La captura de comandos es una lista de acciones y estados, no una transcripción completa de la salida; las mutaciones hechas por shell se detectan con heurística y con la instantánea del wrapper.
- La configuración global actual no debe tocarse desde este espacio de trabajo; el wrapper y el plugin local son la integración reversible.

## Flujo de trabajo obligatorio

1. Inicia con el wrapper y lee los documentos de gobernanza.
2. Busca antes de crear y usa runbooks/decisiones existentes.
3. Define el nivel de documentación: NIVEL 1 no crea archivos; NIVEL 2 crea sesión; NIVEL 3 añade proyecto, ADR si corresponde y handoff.
4. Crea la sesión con `python3 scripts/new-session.py --title "<título>" --project <slug> --agent opencode --objective "<objetivo>"`.
5. Registra comandos reales, resultados, archivos modificados, decisiones, problemas y evidencia; no dejes marcadores de plantilla.
6. Para continuidad usa `python3 scripts/new-handoff.py --title "<título>" --project <slug> --agent opencode --objective "<objetivo>"` y completa las ocho secciones.
7. Actualiza los documentos afectados y [INDEX.md](../INDEX.md) solo si cambió la descubribilidad.
8. Finaliza la sesión de runtime con `python3 scripts/session-track.py finalize --runtime "<rt>" ...` cuando corresponda documentar, y valida con `python3 scripts/validate.py`, `python3 scripts/check-docs.py --strict` y `python3 scripts/session-track.py recover --strict` antes de cerrar.

## Fuentes

- `opencode --version`, `opencode debug config`, `opencode debug paths` y `opencode debug agents`, 2026-12-22.
- `~/.config/opencode/AGENTS.md` y `~/.config/opencode/opencode.jsonc` inspeccionados el 2026-12-22.
- Pruebas de carga de instrucciones en destino frente a fuente canónica y documentación de OpenCode V2 consultada el 2026-12-22.
- [AGENTS.md](../AGENTS.md), [CONVENTIONS.md](../CONVENTIONS.md) y [scripts/opencode-ai-rag.sh](../scripts/opencode-ai-rag.sh).
