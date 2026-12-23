---
id: knowledge-hermes-integration
title: "Integración con Hermes"
type: knowledge
status: VERIFIED
created: 2026-12-22
updated: 2026-12-22
project: ai-rag
tags:
  - hermes
  - integracion-agentes
tools:
  - hermes
confidence: high
related:
  - ../AGENTS.md
  - ../INDEX.md
  - opencode.md
  - ../scripts/hermes-ai-rag.sh
  - ../scripts/session-track.py
  - ../knowledge/technical/ai-rag-runtime.md
---

# Integración con Hermes

## Resumen

Hermes Agent `1.0.0` (`2026.9.24`, revisión local `2e0157dd9307`) inyecta archivos de contexto del proyecto al iniciar, pero descarta los que resuelven fuera del directorio de trabajo. Iniciado en `~/Documents/AI-RAG`, el `AGENTS.md` es un symlink a la fuente de Stow fuera del proyecto y Hermes no lo carga; iniciado en la fuente canónica `~/dotfiles/ai-rag/Documents/AI-RAG/`, sí carga `AGENTS.md`. Medición del 2026-12-22 con `hermes prompt-size --json`: la sección de contexto (`AGENTS.md/cwd files`) pasa de 557 caracteres en el destino a 13 248 en la fuente (el valor varía con el contenido del archivo). Usa el wrapper [scripts/hermes-ai-rag.sh](../scripts/hermes-ai-rag.sh) o inicia Hermes en la fuente canónica.

## Qué carga automáticamente

Orden de prioridad documentado por Hermes para archivos de contexto: `.hermes.md`/`HERMES.md`, `AGENTS.override.md`, `AGENTS.md`, `CLAUDE.md` y `.cursorrules`, con búsqueda en la cadena del repositorio. La regla de contención de symlinks exige que el destino resuelto permanezca dentro del proyecto; por eso el destino de Stow no califica. Comprobación del 2026-12-22 con `hermes prompt-size --json` en ambos directorios y con `hermes -z`.

## Inicio correcto

```bash
~/Documents/AI-RAG/scripts/hermes-ai-rag.sh
```

O, de forma equivalente:

```bash
cd ~/dotfiles/ai-rag/Documents/AI-RAG
hermes
```

Para una consulta no interactiva con el modelo local:

```bash
~/Documents/AI-RAG/scripts/hermes-ai-rag.sh -z \
  "Lee INDEX.md y responde con el título del espacio de trabajo."
```

`--in DIR` también puede apuntar a la fuente canónica si no se usa el wrapper.

## Qué debe consultar explícitamente

Aunque `AGENTS.md` se cargue, el agente debe leer [INDEX.md](../INDEX.md), [CONTEXT.md](../CONTEXT.md), [RULES.md](../RULES.md), [CONVENTIONS.md](../CONVENTIONS.md) y los documentos relevantes del proyecto. Si se inicia en otro directorio, pide explícitamente la lectura de esos archivos o usa el wrapper.

## Captura de runtime, hooks y finalización

- Hermes soporta hooks de gateway, plugins de usuario en `~/.hermes/plugins/`, hooks de shell declarados en `~/.hermes/config.yaml` (con consentimiento y allowlist) y webhooks salientes. Los eventos documentados incluyen `on_session_start`, `on_session_open`, `on_session_end`, `on_session_finalize`, `pre_tool_call`, `post_tool_call` y `pre_llm_call`.
- Según la documentación instalada de Hermes, el gateway solo carga plugins de usuario y no carga plugins de proyecto en `.hermes/plugins/`; por eso no se añadió un plugin de proyecto. Estado verificado el 2026-12-22: no hay hooks configurados en `~/.hermes/config.yaml` y no se modificó la configuración global.
- La captura actual de Hermes proviene del wrapper [scripts/hermes-ai-rag.sh](../scripts/hermes-ai-rag.sh): crea una sesión de runtime local en `~/.local/state/ai-rag/`, registra el objetivo de `-z`/`--oneshot` si existe, toma una instantánea de archivos modificados del espacio de trabajo al terminar y marca `COMPLETED`, `INTERRUPTED` (señal) o `NEEDS_REVIEW` (código de salida no cero) según evidencia explícita.
- No se capturan por herramienta los comandos individuales ni el identificador de sesión de Hermes sin instalar hooks/plugins globales. La salida de comandos y las decisiones humanas deben documentarse manualmente en el documento definitivo correspondiente.
- No hay una nota permanente de sesión. Al cerrar trabajo significativo, actualiza el documento definitivo y vincula el runtime con `python3 scripts/session-track.py finalize --runtime "<rt>" --doc "<ruta>"`; usa `--create-handoff` o `scripts/new-handoff.py` solo si otro agente debe continuar y el destino es `handoff/pending/`.
- Activar hooks de shell o un plugin de usuario en Hermes sería posible en el futuro con autorización explícita y copia de seguridad global; no es necesario para el flujo actual.

## Limitaciones verificadas

- Iniciar en `~/Documents/AI-RAG` no carga `AGENTS.md` por la contención de symlinks de Stow; el wrapper o `cd` a la fuente canónica es obligatorio.
- No se modificaron `~/.hermes/config.yaml`, `~/.hermes/SOUL.md`, skills, plugins ni hooks globales.
- La captura de Hermes es por sesión e instantánea de archivos, no por acción individual; no incluye IDs de sesión de Hermes ni resultados detallados de herramientas.

## Flujo de trabajo obligatorio

1. Inicia con el wrapper y deja que Hermes cargue `AGENTS.md`.
2. Sigue el protocolo común y el orden de recuperación de [AGENTS.md](../AGENTS.md).
3. Busca antes de crear con `rg -n "<palabra-clave>" --glob '*.md'`.
4. Aplica los niveles de documentación: NIVEL 1 no crea archivos; NIVEL 2 actualiza el documento definitivo; NIVEL 3 añade proyecto, ADR si corresponde y handoff temporal solo si hay continuidad.
5. Para continuidad usa `scripts/new-handoff.py` y completa las ocho secciones en `handoff/pending/`.
6. Mantén la configuración específica de Hermes separada de la capa Markdown compartida y nunca guardes secretos de `~/.hermes` en este espacio.
7. Al cerrar trabajo significativo, finaliza o vincula el runtime con `scripts/session-track.py finalize --runtime "<rt>" --doc "<ruta>"` y ejecuta `python3 scripts/session-track.py recover --strict`.

## Fuentes

- `hermes --version`, `hermes --help`, `hermes hooks list`, `hermes hooks doctor` y documentación local de context files/hooks en `~/.hermes/hermes-agent/website/docs/`, 2026-12-22.
- Pruebas con `hermes prompt-size --json`, `hermes -z` y `hermes hooks list` en destino y fuente canónica, 2026-12-22.
- [AGENTS.md](../AGENTS.md), [CONVENTIONS.md](../CONVENTIONS.md), [scripts/hermes-ai-rag.sh](../scripts/hermes-ai-rag.sh) y [runbooks/maintenance/operar-sesiones-runtime.md](../runbooks/maintenance/operar-sesiones-runtime.md).
