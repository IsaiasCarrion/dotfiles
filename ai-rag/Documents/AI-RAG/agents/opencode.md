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
  - ../knowledge/technical/ai-rag-runtime.md
---

# Integración con OpenCode

## Resumen

OpenCode `2.6.6` carga las instrucciones compartidas del proyecto cuando el directorio de trabajo es la fuente canónica `~/dotfiles/ai-rag/Documents/AI-RAG/` y también cuando es el destino `~/Documents/AI-RAG` en la verificación independiente del 2026-12-22, pese a que `AGENTS.md` es un symlink a la fuente. Una comprobación anterior había observado que el destino no las cargaba; esa afirmación no se reprodujo en esta prueba. Usa el wrapper [scripts/opencode-ai-rag.sh](../scripts/opencode-ai-rag.sh) como vía uniforme de inicio en la fuente y registro de runtime.

## Qué carga automáticamente

- `~/.config/opencode/AGENTS.md` (reglas globales Ponytail Lite), siempre.
- `AGENTS.md` del directorio de trabajo y de sus ancestros dentro del proyecto; en la verificación actual también se cargó el symlink del destino.
- Los documentos enumerados en la configuración `instructions` existente.
- Los archivos de configuración `opencode.json`/`opencode.jsonc` globales y del proyecto.

Comprobación realizada el 2026-12-22 con `opencode run --archived --format json` y un prompt que prohibía usar herramientas: tanto en la fuente canónica como en el destino `~/Documents/AI-RAG`, OpenCode respondió con contenido exclusivo de `AGENTS.md` de AI-RAG (`AI_RAG_CONTEXT_OK` y el H1 del archivo); la prueba de control en `/tmp` respondió `SIN_CONTEXTO`. El wrapper cambia al directorio fuente antes de ejecutar `opencode` y conserva todos los argumentos.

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

Aunque `AGENTS.md` se cargue, el agente debe leer [INDEX.md](../INDEX.md), [CONTEXT.md](../CONTEXT.md), [RULES.md](../RULES.md), [CONVENTIONS.md](../CONVENTIONS.md) y los documentos relevantes de proyecto, arquitectura, decisiones, conocimiento, runbooks, investigación y handoffs pendientes. La búsqueda es determinista con `rg`; no hay base vectorial.

## Captura de runtime, hooks y finalización

- El plugin local de OpenCode fue retirado del paquete en la v1.5; el espacio de trabajo no contiene configuración ni código específico de OpenCode. No se modificó `~/.config/opencode/` ni se copió el plugin a configuración personal.
- El wrapper [scripts/opencode-ai-rag.sh](../scripts/opencode-ai-rag.sh) crea una sesión de runtime local en `~/.local/state/ai-rag/`, toma una instantánea de archivos modificados del espacio de trabajo al terminar y cierra con `COMPLETED`, `INTERRUPTED` (señal) o `NEEDS_REVIEW` (código de salida no cero) según evidencia explícita. Los comandos de inspección del propio binario no inician sesión.
- No se capturan comandos ni herramientas individuales de OpenCode: la captura es por sesión e instantánea de archivos, igual que en Hermes. La salida completa de comandos y las decisiones humanas deben documentarse manualmente en el documento definitivo correspondiente.
- No hay una nota permanente de sesión. Al cerrar trabajo significativo, actualiza el documento definitivo (proyecto, arquitectura, conocimiento, runbook o decisión) y vincula el runtime con `python3 scripts/session-track.py finalize --runtime "<rt>" --doc "<ruta>"`; usa `--create-handoff` o `scripts/new-handoff.py` solo si otro agente debe continuar y el destino es `handoff/pending/`.
- OpenCode guarda además su historial privado en `~/.local/share/opencode/opencode.db`; ese historial no es la memoria compartida y no se sincroniza con el espacio de trabajo.

## Limitaciones verificadas

- La carga de `AGENTS.md` en el destino con symlinks se comportó de forma distinta entre observaciones: el 2026-12-22 la prueba actual sí la verificó; conviene mantener el wrapper o iniciar en la fuente por uniformidad con Hermes y con la captura de runtime.
- La captura de OpenCode es una instantánea de archivos modificados y estado de ejecución, no una transcripción de comandos, herramientas o conversaciones.
- La configuración global actual no debe tocarse desde este espacio de trabajo. La integración documental es independiente de OpenCode y sobrevive a cambios del agente.

## Flujo de trabajo obligatorio

1. Inicia con el wrapper y lee los documentos de gobernanza.
2. Busca antes de crear y usa runbooks, decisiones y conocimiento existentes.
3. Define el nivel de documentación: NIVEL 1 no crea archivos; NIVEL 2 actualiza el documento definitivo; NIVEL 3 añade proyecto, ADR si corresponde y handoff temporal solo si hay continuidad.
4. Registra comandos reales, resultados, archivos modificados, decisiones, problemas y evidencia en el documento definitivo; no dejes marcadores de plantilla.
5. Para continuidad usa `python3 scripts/new-handoff.py --title "<título>" --project <slug> --agent opencode --objective "<objetivo>"` y completa las ocho secciones en `handoff/pending/`.
6. Actualiza los documentos afectados y [INDEX.md](../INDEX.md) solo si cambió la descubribilidad.
7. Finaliza la sesión de runtime con `python3 scripts/session-track.py finalize --runtime "<rt>" --doc "<ruta>"` cuando corresponda, y valida con `python3 scripts/validate.py`, `python3 scripts/check-docs.py --strict` y `python3 scripts/session-track.py recover --strict` antes de cerrar.

## Fuentes

- `opencode --version`, `opencode debug config`, `opencode debug paths` y `opencode debug agents`, 2026-12-22.
- `~/.config/opencode/AGENTS.md` y `~/.config/opencode/opencode.jsonc` inspeccionados el 2026-12-22.
- Pruebas de carga de instrucciones en destino, fuente canónica y control `/tmp` realizadas el 2026-12-22 con OpenCode `2.6.6`; documentación de OpenCode V2 consultada el 2026-12-22.
- [AGENTS.md](../AGENTS.md), [CONVENTIONS.md](../CONVENTIONS.md), [scripts/opencode-ai-rag.sh](../scripts/opencode-ai-rag.sh) y [runbooks/maintenance/operar-sesiones-runtime.md](../runbooks/maintenance/operar-sesiones-runtime.md).
