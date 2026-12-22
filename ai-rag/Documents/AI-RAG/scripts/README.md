# scripts/

Herramientas locales de operación y validación para la base de conocimiento. Usan Bash y Python 3 con la biblioteca estándar/PyYAML disponible; no instalan servicios ni dependencias.

## validate.py

Ejecuta desde la raíz del espacio de trabajo o por ruta:

```bash
python3 scripts/validate.py
```

Verifica que los archivos raíz obligatorios existan y sean legibles, que no haya symlinks rotos, que los archivos destino de Stow resuelvan a la fuente, que el frontmatter YAML sea válido, que los ID sean únicos y que resuelvan las rutas de `related:` y los enlaces Markdown relativos, además de escanear secretos evidentes. Es de solo lectura.

## new-session.py

Crea una sesión pendiente numerada en `sessions/active/` a partir de [templates/session.md](../templates/session.md), asigna el siguiente ID libre y aplica Stow cuando se usa la fuente canónica.

```bash
python3 scripts/new-session.py --title "Título de la sesión" \
  --project ai-rag --agent opencode --objective "Objetivo concreto"
```

Opciones útiles: `--slug`, `--status`, `--no-stow` y `--root` para pruebas en una copia temporal.

## new-handoff.py

Crea un handoff operativo en `handoff/` a partir de [templates/handoff.md](../templates/handoff.md), asigna ID y aplica Stow cuando se usa la fuente canónica.

```bash
python3 scripts/new-handoff.py --title "Continuación del trabajo" \
  --project ai-rag --agent opencode --objective "Qué debe continuar el siguiente agente"
```

## check-docs.py

Recordatorio de solo lectura para sesiones activas y handoffs abiertos: verifica secciones obligatorias y marcadores de plantilla sin completar. Sin `--strict` devuelve código 0 aunque haya avisos; con `--strict` devuelve 1.

```bash
python3 scripts/check-docs.py
python3 scripts/check-docs.py --strict
```

## session-track.py

Gestiona el estado de runtime local de las sesiones (por defecto `~/.local/state/ai-rag/`, sobrescribible con `AI_RAG_STATE_DIR` o `--state-dir`). No modifica el frontmatter de los documentos Markdown. Usa Python estándar y escritura atómica con bloqueo.

```bash
python3 scripts/session-track.py list
python3 scripts/session-track.py show --runtime "<rt>" --json
python3 scripts/session-track.py recover --strict
python3 scripts/session-track.py recover --stale-hours 24 --mark-needs-review
python3 scripts/session-track.py finalize --runtime "<rt>" \
  --title "Título de la sesión" --objective "Objetivo" \
  --create-doc --create-handoff --handoff-title "Continuación"
python3 scripts/session-track.py set-doc --runtime "<rt>" \
  --doc "sessions/archive/<archivo>.md"
```

- Estados de runtime: `ACTIVE`, `COMPLETED`, `INTERRUPTED`, `NEEDS_REVIEW`.
- `recover` es de solo lectura sin `--mark-needs-review`; informa sesiones inactivas (sin declararlas interrumpidas por tiempo), interrupciones explícitas, cambios sin documento y handoffs incompletos. Con `--strict` devuelve código 1 si hay hallazgos.
- `finalize` crea o vincula documento de sesión y handoff solo cuando se solicita; `--no-doc` evita exigir documentación en trabajo de solo lectura. En pruebas usa `--root <copia>` y `--no-stow`.
- El plugin local `.opencode/plugins/ai-rag-session.ts` consume el estado y registra acciones de OpenCode; el wrapper de OpenCode escribe `context.json` para compartir proyecto y directorio de estado con el plugin.

## opencode-ai-rag.sh y hermes-ai-rag.sh

Wrappers que cambian al directorio de la fuente canónica, ejecutan el agente con todos los argumentos y registran estado de runtime. Son necesarios porque ambos agentes ignoran `AGENTS.md` cuando se inician en el destino con symlinks.

```bash
~/Documents/AI-RAG/scripts/opencode-ai-rag.sh
~/Documents/AI-RAG/scripts/hermes-ai-rag.sh
```

OpenCode captura acciones mediante el plugin local y una instantánea de archivos del wrapper; Hermes registra inicio, objetivo, instantánea de archivos y estado final desde el wrapper, sin hooks globales. Los marcadores temporales de instantánea viven en `~/.local/state/ai-rag/markers/`.

## Orden recomendado

1. Iniciar con el wrapper correspondiente.
2. Crear sesión o handoff con los scripts solo cuando el nivel de documentación lo requiera; el trabajo de solo lectura no crea documentos.
3. Finalizar o vincular la sesión de runtime con `session-track.py finalize` y completar el contenido real.
4. Ejecutar `python3 scripts/check-docs.py --strict` y `python3 scripts/session-track.py recover --strict`.
5. Ejecutar `python3 scripts/validate.py`.
