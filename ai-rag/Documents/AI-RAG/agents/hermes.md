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
  - ../research/ai-rag-session-capture.md
---

# Integración con Hermes

## Resumen

Hermes Agent `1.0.0` (`2026.9.24`, revisión local `2e0157dd9307`) inyecta archivos de contexto del proyecto al iniciar, pero descarta los que resuelven fuera del directorio de trabajo. Iniciado en `~/Documents/AI-RAG`, el `AGENTS.md` es un symlink a la fuente de Stow fuera del proyecto y Hermes no lo carga; iniciado en la fuente canónica `~/dotfiles/ai-rag/Documents/AI-RAG/`, sí carga `AGENTS.md` y el prompt de contexto aumenta de unos 557 a unos 7661 caracteres. Usa el wrapper [scripts/hermes-ai-rag.sh](../scripts/hermes-ai-rag.sh) o inicia Hermes en la fuente canónica.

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

## Captura de sesión, hooks y finalización

- Hermes soporta hooks de gateway, plugins de usuario en `~/.hermes/plugins/`, hooks de shell declarados en `~/.hermes/config.yaml` (con consentimiento y allowlist) y webhooks salientes. Los eventos documentados incluyen `on_session_start`, `on_session_open`, `on_session_end`, `on_session_finalize`, `pre_tool_call`, `post_tool_call` y `pre_llm_call`.
- Según la documentación instalada de Hermes, el gateway solo carga plugins de usuario y no carga plugins de proyecto en `.hermes/plugins/`; por eso no se añadió un plugin de proyecto. Estado verificado el 2026-12-22: no hay hooks configurados en `~/.hermes/config.yaml` y no se modificó la configuración global.
- La captura actual de Hermes proviene del wrapper `scripts/hermes-ai-rag.sh`: crea una sesión de runtime local en `~/.local/state/ai-rag/`, registra el objetivo de `-z`/`--oneshot` si existe, toma una instantánea de archivos modificados del espacio de trabajo al terminar y marca `COMPLETED`, `INTERRUPTED` (señal) o `NEEDS_REVIEW` (código de salida no cero) según evidencia explícita.
- No se capturan por herramienta los comandos individuales ni el identificador de sesión de Hermes sin instalar hooks/plugins globales. La salida de comandos y las decisiones humanas deben documentarse manualmente.
- Hermes guarda sus sesiones en `~/.hermes/state.db`; no sustituye los registros Markdown. Al cerrar trabajo significativo, usa `scripts/session-track.py finalize` para crear o vincular sesión y handoff, completa el contenido y valida con `scripts/validate.py`, `scripts/check-docs.py --strict` y `scripts/session-track.py recover --strict`.
- Activar hooks de shell o un plugin de usuario en Hermes sería posible en el futuro con autorización explícita y copia de seguridad global; no es necesario para el flujo actual.

## Limitaciones verificadas

- Iniciar en `~/Documents/AI-RAG` no carga `AGENTS.md` por la contención de symlinks de Stow; el wrapper o `cd` a la fuente canónica es obligatorio.
- No se modificaron `~/.hermes/config.yaml`, `~/.hermes/SOUL.md`, skills, plugins ni hooks globales.
- La captura de Hermes es por sesión e instantánea de archivos, no por acción individual; no incluye IDs de sesión de Hermes ni resultados detallados de herramientas.

## Flujo de trabajo obligatorio

1. Inicia con el wrapper y deja que Hermes cargue `AGENTS.md`.
2. Sigue el protocolo común y el orden de recuperación de [AGENTS.md](../AGENTS.md).
3. Busca antes de crear con `rg -n "<palabra-clave>" --glob '*.md'`.
4. Aplica los niveles de documentación: NIVEL 1 no crea archivos; NIVEL 2 crea sesión; NIVEL 3 añade proyecto, ADR si corresponde y handoff.
5. Crea sesiones y handoffs con `scripts/new-session.py` y `scripts/new-handoff.py`, completa las secciones y valida con `scripts/validate.py` y `scripts/check-docs.py`.
6. Mantén la configuración específica de Hermes separada de la capa Markdown compartida y nunca guardes secretos de `~/.hermes` en este espacio.
7. Al cerrar trabajo significativo, finaliza o vincula la sesión de runtime con `scripts/session-track.py finalize` y ejecuta `scripts/session-track.py recover --strict`.

## Fuentes

- `hermes --version`, `hermes --help`, `hermes hooks list`, `hermes hooks doctor` y documentación local de context files/hooks en `~/.hermes/hermes-agent/website/docs/`, 2026-12-22.
- Pruebas con `hermes prompt-size --json`, `hermes -z` y `hermes hooks list` en destino y fuente canónica, 2026-12-22.
- [AGENTS.md](../AGENTS.md), [CONVENTIONS.md](../CONVENTIONS.md) y [scripts/hermes-ai-rag.sh](../scripts/hermes-ai-rag.sh).
