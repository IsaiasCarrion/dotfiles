# scripts/

Herramientas locales de operación y validación para la base de conocimiento. Usan Bash y Python 3 con la biblioteca estándar y PyYAML disponible; no instalan servicios ni dependencias. No contienen configuración personal de agentes.

## validate.py

Ejecuta desde la raíz del espacio de trabajo o por ruta:

```bash
python3 scripts/validate.py
```

Verifica archivos y directorios obligatorios, symlinks y consistencia con la fuente Stow en ambos sentidos, frontmatter YAML, IDs únicos, tipos y estados, rutas `related`/`source`, enlaces Markdown relativos, secretos evidentes, rutas eliminadas, archivos temporales o cachés, documentos huérfanos y permisos de scripts. Por defecto valida el destino `~/Documents/AI-RAG`; acepta otra raíz como argumento. Es de solo lectura.

## new-handoff.py

Crea un handoff temporal con ID único en `handoff/pending/` a partir de [templates/handoff.md](../templates/handoff.md), asigna el siguiente ID libre y aplica Stow cuando se usa la fuente canónica.

```bash
python3 scripts/new-handoff.py --title "Continuación del trabajo" \
  --project ai-rag --agent opencode --objective "Qué debe continuar el siguiente agente"
```

Completa las ocho secciones obligatorias; no dejes marcadores de plantilla. El handoff no se archiva: cuando termina la continuidad, integra la información en el documento definitivo y retíralo.

## check-docs.py

Comprobación de solo lectura para handoffs en `handoff/pending/`: verifica las ocho secciones obligatorias y que no queden marcadores de plantilla. Sin `--strict` devuelve 0 aunque haya avisos; con `--strict` devuelve 1.

```bash
python3 scripts/check-docs.py
python3 scripts/check-docs.py --strict
```

## session-track.py

Gestiona el estado de runtime local de las sesiones (por defecto `~/.local/state/ai-rag/`, sobrescribible con `AI_RAG_STATE_DIR` o `--state-dir`). No modifica frontmatter ni crea notas permanentes de sesión. Usa Python estándar y escritura atómica con bloqueo.

```bash
python3 scripts/session-track.py list
python3 scripts/session-track.py show --runtime "<rt>" --json
python3 scripts/session-track.py recover --strict
python3 scripts/session-track.py recover --stale-hours 24 --mark-needs-review
python3 scripts/session-track.py finalize --runtime "<rt>" \
  --doc "projects/development/ai-rag/overview.md"
python3 scripts/session-track.py finalize --runtime "<rt>" \
  --doc "<ruta-definitiva>" --create-handoff --handoff-title "Continuación"
python3 scripts/session-track.py set-doc --runtime "<rt>" --doc "<ruta>"
python3 scripts/session-track.py set-handoff --runtime "<rt>" \
  --handoff "handoff/pending/<archivo>.md"
python3 scripts/session-track.py complete --runtime "<rt>" --exit-code 0
python3 scripts/session-track.py interrupt --runtime "<rt>" --exit-code 130 \
  --reason "proceso terminado por señal 2"
```

- Estados de runtime: `ACTIVE`, `COMPLETED`, `INTERRUPTED`, `NEEDS_REVIEW`.
- `finalize --doc` y `set-doc` vinculan un documento definitivo existente; `--create-handoff` escribe solo en `handoff/pending/`. `--no-doc` evita exigir documentación en trabajo de solo lectura; `--require-doc` la exige explícitamente.
- `recover` es de solo lectura sin `--mark-needs-review`; informa sesiones inactivas (sin declararlas interrumpidas por tiempo), interrupciones explícitas, cambios sin documento y handoffs incompletos. Con `--strict` devuelve 1 si hay hallazgos.
- En pruebas usa un `--state-dir` temporal; con copias de trabajo usa `--root <copia>` y `--no-stow`.

## opencode-ai-rag.sh y hermes-ai-rag.sh

Wrappers que cambian al directorio de la fuente canónica, ejecutan el agente con todos los argumentos y registran estado de runtime. Son necesarios para Hermes porque no carga `AGENTS.md` iniciado en el destino con symlinks; en OpenCode `2.6.6` la verificación actual también cargó el archivo en destino, pero el wrapper se mantiene como vía uniforme y de captura de runtime.

```bash
~/Documents/AI-RAG/scripts/opencode-ai-rag.sh
~/Documents/AI-RAG/scripts/hermes-ai-rag.sh
```

Ambos registran inicio, objetivo cuando existe, archivos modificados por instantánea y estado final (`COMPLETED`, `INTERRUPTED` o `NEEDS_REVIEW`) desde el wrapper. No hay plugin local ni hooks globales; no se capturan comandos ni herramientas individuales. Los marcadores temporales viven en `~/.local/state/ai-rag/markers/`.

## Orden recomendado

1. Iniciar con el wrapper correspondiente.
2. Documentar el trabajo significativo en su ubicación definitiva (`projects/`, `architecture/`, `knowledge/`, `runbooks/` o `decisions/ADR/`).
3. Si otro agente debe continuar, crear un handoff con `scripts/new-handoff.py` y completar sus secciones en `handoff/pending/`.
4. Finalizar o vincular la sesión de runtime con `session-track.py finalize --doc "<ruta>"` (y `--handoff` si aplica).
5. Ejecutar `python3 scripts/check-docs.py --strict`, `python3 scripts/session-track.py recover --strict` y `python3 scripts/validate.py`.
