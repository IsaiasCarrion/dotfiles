---
id: runbook-operar-sesiones-runtime
title: "Operar sesiones de runtime y handoffs de AI-RAG"
type: runbook
status: VERIFIED
created: 2026-12-22
updated: 2026-12-22
project: ai-rag
tags:
  - ai-rag
  - runtime
  - mantenimiento
  - handoffs
tools:
  - terminal
confidence: high
related:
  - ../../INDEX.md
  - ../../AGENTS.md
  - ../../RULES.md
  - ../../CONVENTIONS.md
  - ../../knowledge/technical/ai-rag-runtime.md
  - ../../architecture/workflows/documentation.md
  - ../../scripts/session-track.py
---

# Operar sesiones de runtime y handoffs de AI-RAG

## Propósito

Consultar, vincular y cerrar el estado de runtime de una sesión de agente sin crear notas permanentes de sesión, y gestionar handoffs temporales en `handoff/pending/`.

## Alcance

Aplica a la fuente canónica `~/dotfiles/ai-rag/Documents/AI-RAG/` y al estado local `~/.local/state/ai-rag/`. No cubre instalación de agentes ni cambios de configuración personal.

## Requisitos previos

- Ejecutar desde la raíz de la fuente canónica.
- Tener Python 3 y permisos de escritura en `~/.local/state/ai-rag/` o en el directorio indicado por `AI_RAG_STATE_DIR`/`--state-dir`.
- Para pruebas, usar un `--state-dir` temporal y `--no-stow`; para cambios en la fuente canónica, aplicar Stow desde `~/dotfiles` sin `--adopt`.

## Procedimiento

### 1. Iniciar un agente con captura de runtime

```bash
~/Documents/AI-RAG/scripts/opencode-ai-rag.sh
~/Documents/AI-RAG/scripts/hermes-ai-rag.sh
```

**Resultado esperado:** el wrapper cambia a la fuente canónica, crea una sesión `ACTIVE` en el estado local, ejecuta el agente y al salir registra archivos modificados por instantánea y cierra con `COMPLETED`, `INTERRUPTED` o `NEEDS_REVIEW`.

### 2. Consultar el estado de runtime

```bash
python3 scripts/session-track.py list
python3 scripts/session-track.py show --runtime "<rt>" --json
```

**Resultado esperado:** lista o detalle de sesiones con agente, proyecto, estado, vínculos y archivos modificados.

### 3. Actualizar la documentación definitiva y vincular el runtime

Actualiza primero el documento que corresponda (`knowledge/`, `runbooks/`, `architecture/`, `decisions/ADR/` o `projects/`). Después vincula el runtime al documento existente:

```bash
python3 scripts/session-track.py finalize --runtime "<rt>" \
  --doc "projects/development/ai-rag/overview.md"
```

Si el documento ya fue creado o movido, usa `set-doc`:

```bash
python3 scripts/session-track.py set-doc --runtime "<rt>" \
  --doc "<ruta-relativa-al-espacio>"
```

**Resultado esperado:** el JSON de runtime registra `session_document` y el `document_id`; no se crea ninguna nota de sesión.

### 4. Gestionar un handoff temporal

Solo si otro agente debe continuar, crea un handoff en `handoff/pending/`:

```bash
python3 scripts/new-handoff.py --title "<título>" --project ai-rag \
  --agent opencode --objective "<objetivo>"
```

O desde el runtime:

```bash
python3 scripts/session-track.py finalize --runtime "<rt>" \
  --doc "<ruta-definitiva>" --create-handoff \
  --handoff-title "<título>" --objective "<objetivo>"
```

Completa las ocho secciones obligatorias de [templates/handoff.md](../../templates/handoff.md) y vincula el handoff con `set-handoff` si se creó aparte:

```bash
python3 scripts/session-track.py set-handoff --runtime "<rt>" \
  --handoff "handoff/pending/<archivo>.md"
```

**Resultado esperado:** el handoff existe en `handoff/pending/`, sin marcadores de plantilla. Al cerrar la continuidad, integra la información en el documento definitivo y retira el handoff obsoleto; no se archiva.

### 5. Cerrar una sesión de runtime

```bash
python3 scripts/session-track.py complete --runtime "<rt>" --exit-code 0
python3 scripts/session-track.py interrupt --runtime "<rt>" --exit-code 130 \
  --reason "proceso terminado por señal 2"
python3 scripts/session-track.py needs-review --runtime "<rt>" \
  --reason "resultado no verificado"
```

**Resultado esperado:** el estado cambia al valor indicado solo por evidencia explícita. `complete` no elimina un documento vinculado ni crea uno nuevo.

### 6. Recuperar y validar

```bash
python3 scripts/session-track.py recover --strict
python3 scripts/check-docs.py --strict
python3 scripts/validate.py
```

`recover` es de solo lectura por defecto; `--mark-needs-review` solo marca `NEEDS_REVIEW` sesiones inactivas, nunca `INTERRUPTED` por tiempo. `check-docs` revisa secciones y marcadores de handoffs pendientes. `validate.py` revisa estructura, frontmatter, enlaces, rutas eliminadas, huérfanos, permisos de scripts y consistencia Stow.

**Resultado esperado:** `validate.py` termina con `PASS: all checks succeeded`; `recover` y `check-docs` no informan problemas salvo sesiones realmente pendientes.

## Verificación

```bash
python3 scripts/session-track.py list
python3 scripts/check-docs.py --strict
python3 scripts/validate.py
```

Comprobar que el estado de runtime sigue en `~/.local/state/ai-rag/` y que no aparece ningún documento nuevo de sesión en el espacio de trabajo.

## Reversión

- Handoff temporal: si ya no es necesario, retíralo de `handoff/pending/` después de comprobar que la información está en el documento definitivo; conserva una copia si hubo cambios no integrados.
- Vínculo de runtime: ejecuta `set-doc` con el documento correcto o actualiza el JSON de runtime con una copia previa; no borres el estado de sesiones activas.
- Cambios de documentación o scripts: restaura desde la copia de seguridad fechada y ejecuta `cd ~/dotfiles && stow -R -v ai-rag` (nunca `stow --adopt`).

## Modos de fallo

| Síntoma | Causa | Acción |
| --- | --- | --- |
| `ERROR: no existe el documento` | La ruta pasada a `finalize --doc` no existe. | Corrección: verifica la ruta relativa a la raíz; crea primero el documento definitivo. |
| `recover` informa cambios sin documentación | El wrapper detectó archivos modificados y no hay `session_document`. | Actualiza el documento definitivo y ejecuta `finalize --doc` o `set-doc`. |
| Handoff incompleto | Faltan secciones obligatorias o quedan marcadores `<...>`. | Completa el handoff o retíralo si ya no hay continuidad. |
| Stow no refleja cambios | La fuente y el destino no están sincronizados. | Ejecuta `cd ~/dotfiles && stow -R -v ai-rag`; revisa enlaces rotos y nunca uses `--adopt`. |

## Notas de cambios

- 2026-12-22 — Runbook creado para el flujo sin sesiones permanentes y handoffs en `handoff/pending/`.

## Fuentes

- Tested: 2026-12-22 on host Linux/Omarchy con estado temporal y pruebas de `session-track.py`, `check-docs.py` y `validate.py`.
- [Convenciones](../../CONVENTIONS.md), [reglas](../../RULES.md) y [runtime de AI-RAG](../../knowledge/technical/ai-rag-runtime.md), 2026-12-22.
