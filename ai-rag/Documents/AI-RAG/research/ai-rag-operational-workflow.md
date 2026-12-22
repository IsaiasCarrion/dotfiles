---
id: research-ai-rag-operational-workflow
title: "Flujo operativo multiagente de AI-RAG"
type: research
status: VERIFIED
created: 2026-12-22
updated: 2026-12-22
project: ai-rag
tags:
  - ai-rag
  - operacion
  - opencode
  - hermes
  - handoff
tools:
  - opencode
  - hermes
  - terminal
source:
  - path: ../scripts/validate.py
  - path: ../scripts/check-docs.py
related:
  - ../INDEX.md
  - ../AGENTS.md
  - ../RULES.md
  - ../CONVENTIONS.md
  - ../projects/development/ai-rag.md
  - ../decisions/ADR-0001-iniciar-agentes-desde-fuente-stow.md
  - ../handoff/2026-12-22-flujo-operativo-multiagente.md
  - ../sessions/archive/2026-12-22-flujo-operativo-multiagente.md
confidence: high
---

# Flujo operativo multiagente de AI-RAG

## Resumen

La segunda etapa convierte el espacio de trabajo en un sistema operativo de memoria técnica compartida entre OpenCode, Hermes y agentes futuros. La auditoría comprobó una limitación crítica de Stow: ambos agentes ignoran `AGENTS.md` cuando se inician en el destino con symlinks `~/Documents/AI-RAG`; iniciados en la fuente canónica `~/dotfiles/ai-rag/Documents/AI-RAG/` sí lo cargan. Se implementaron wrappers de inicio, un protocolo común, tres niveles objetivos de documentación, scripts de sesión/handoff/recordatorio y un handoff operativo separado de la cola de revisión humana. No se modificaron configuraciones globales ni se añadieron dependencias, servicios o bases de datos.

## Arquitectura operativa

- **Fuente canónica:** `~/dotfiles/ai-rag/Documents/AI-RAG/`, editada directamente y gestionada con GNU Stow.
- **Destino de lectura:** `~/Documents/AI-RAG`, con symlinks por archivo y directorios reales (`--no-folding`).
- **Capa compartida:** documentos Markdown en español, frontmatter canónico, enlaces relativos y búsqueda determinista con `rg`.
- **Inicio de agentes:** `scripts/opencode-ai-rag.sh` y `scripts/hermes-ai-rag.sh` cambian a la fuente canónica y ejecutan el agente con todos los argumentos.
- **Memoria:** documentos de gobernanza, proyectos, decisiones, conocimiento, runbooks, investigación, sesiones y handoffs. El historial de chat no es la fuente de verdad.
- **Herramientas locales:** Python estándar/PyYAML y Bash; `validate.py`, `check-docs.py`, `new-session.py` y `new-handoff.py`.
- **Revisión humana:** `handoff/TO-REVIEW.md` y `handoff/approved/` siguen siendo la única compuerta de aprobación y promoción.

## Flujo operativo

### Inicio

1. Iniciar el agente con el wrapper correspondiente para cargar `AGENTS.md`.
2. Leer [INDEX.md](../INDEX.md), [CONTEXT.md](../CONTEXT.md), [RULES.md](../RULES.md) y [CONVENTIONS.md](../CONVENTIONS.md).
3. Identificar el proyecto y consultar su documento en `projects/`.
4. Buscar decisiones, arquitectura, conocimiento, runbooks y sesiones anteriores con `rg` antes de crear algo.
5. Determinar el nivel de documentación y registrar solo lo que corresponda.

### Durante el trabajo

- Registrar comandos relevantes y resultados reales, archivos modificados y evidencia.
- Separar hechos `VERIFIED`, suposiciones `ASSUMED`, propuestas `PROPOSED` y pendientes `PENDING`.
- Actualizar el documento existente en lugar de duplicar.
- No dejar marcadores de plantilla en documentos activos.

### Finalización

- Nivel 1: no crear archivos ni sesión.
- Nivel 2: completar la sesión activa, archivar y validar.
- Nivel 3: además actualizar proyecto, registrar ADR si hay decisión relevante y crear handoff operativo.
- Actualizar [INDEX.md](../INDEX.md) solo cuando cambie la descubribilidad.
- Ejecutar `python3 scripts/validate.py` y `python3 scripts/check-docs.py --strict`.

### Criterios objetivos de nivel

| Nivel | Criterio objetivo | Documentación |
| --- | --- | --- |
| NIVEL 1 — Trivial | Sin cambios persistentes en archivos, configuración, código o infraestructura | Ninguna sesión formal |
| NIVEL 2 — Técnico | Al menos un cambio persistente en archivos, configuración, código o infraestructura | Sesión con comandos, archivos, resultados y validación |
| NIVEL 3 — Proyecto | Cambia estado/alcance/arquitectura del proyecto, coordina varias sesiones o requiere continuidad de otro agente | Sesión + proyecto + ADR si corresponde + handoff operativo |

## Integración de OpenCode

- **Carga real:** OpenCode `2.6.6` carga las instrucciones globales y el `AGENTS.md` del proyecto cuando el directorio de trabajo es la fuente canónica. En `~/Documents/AI-RAG` no lo carga porque el symlink resuelve fuera del directorio; puede leer archivos con herramientas, pero no recibe el protocolo automáticamente.
- **Uso:** `scripts/opencode-ai-rag.sh` o `cd ~/dotfiles/ai-rag/Documents/AI-RAG && opencode`.
- **Hooks:** V2 usa plugins TypeScript en `.opencode/plugins/` con `Plugin.define({ id, setup(ctx) })`; no hay hooks de shell simples. No se instaló ningún plugin.
- **Finalización:** no existe una escritura automática del registro de sesión; el agente debe crear/completar la sesión y ejecutar las validaciones. El historial SQLite de OpenCode no es memoria compartida.
- **Limitación:** el destino con symlinks no sirve como `cwd` para cargar instrucciones; el wrapper es la solución local y reversible.
- Detalle: [agents/opencode.md](../agents/opencode.md).

## Integración de Hermes

- **Carga real:** Hermes `1.0.0` busca archivos de contexto (`.hermes.md`/`HERMES.md`, `AGENTS.override.md`, `AGENTS.md`, `CLAUDE.md`, `.cursorrules`) y descarta los que resuelven fuera del proyecto. En `~/Documents/AI-RAG` no carga `AGENTS.md`; en la fuente canónica el contexto medido con `hermes prompt-size --json` pasó de unos 557 a unos 7661 caracteres.
- **Uso:** `scripts/hermes-ai-rag.sh` o `cd ~/dotfiles/ai-rag/Documents/AI-RAG && hermes`.
- **Hooks:** dispone de hooks de gateway, plugins, hooks de shell en `~/.hermes/config.yaml` con consentimiento/allowlist y webhooks salientes. Eventos relevantes: `pre_llm_call`, `pre_tool_call`, `post_tool_call`, `on_session_start`, `on_session_end` y `on_session_finalize`.
- **Estado:** `hermes hooks list` y `hermes hooks doctor` confirman que no hay hooks configurados; no se editó la configuración global.
- **Finalización:** no se activó un hook de cierre; el agente debe crear/completar la sesión y validar antes de terminar.
- Detalle: [agents/hermes.md](../agents/hermes.md).

## Automatizaciones implementadas

| Herramienta | Función | Estado |
| --- | --- | --- |
| `scripts/opencode-ai-rag.sh` | Inicia OpenCode en la fuente canónica para cargar `AGENTS.md` | Implementado y probado |
| `scripts/hermes-ai-rag.sh` | Inicia Hermes en la fuente canónica para cargar `AGENTS.md` | Implementado y probado |
| `scripts/new-session.py` | Crea sesión numerada `PENDING`, asigna ID y aplica Stow | Implementado y probado |
| `scripts/new-handoff.py` | Crea handoff operativo `PENDING`, asigna ID y aplica Stow | Implementado y probado |
| `scripts/check-docs.py` | Recordatorio de secciones y marcadores sin completar; `--strict` falla con código 1 | Implementado y probado |
| `scripts/validate.py` | Validación estructural existente | Reutilizado |
| Hooks OpenCode/Hermes | Automatización de inicio/fin o recordatorios | No activados: requieren plugin o configuración global y autorización |
| Integración Git | Sin `git add .` ni commits automáticos | Solo comandos manuales documentados; no se instalaron hooks de Git |

Prioridad respetada: fiabilidad, simplicidad, bajo consumo, compatibilidad y mantenibilidad. No se añadieron dependencias, servicios ni bases de datos.

## Handoffs operativos entre agentes

- Se crean en `handoff/YYYY-MM-DD-<tema>.md` con `type: handoff`, `status: PENDING` e ID `handoff-YYYY-MM-DD-NNN`.
- Plantilla: [templates/handoff.md](../templates/handoff.md); creación: `python3 scripts/new-handoff.py --title ... --project ... --agent ... --objective ...`.
- Secciones obligatorias: Proyecto, Objetivo, Estado actual, Cambios realizados, Evidencia, Problemas conocidos, Próximas acciones y Archivos relevantes.
- No reemplazan `handoff/TO-REVIEW.md` ni autorizan promociones; el siguiente agente lee el handoff y continúa sin depender del chat.
- Handoff real de esta etapa: [handoff/2026-12-22-flujo-operativo-multiagente.md](../handoff/2026-12-22-flujo-operativo-multiagente.md).

## Pruebas controladas

| # | Prueba | Comando o método | Resultado verificado |
| --- | --- | --- | --- |
| 1 | OpenCode inicia y encuentra AI-RAG | `scripts/opencode-ai-rag.sh run --model ollama/qwen3.5:9b ...` | PASS — leyó `INDEX.md` y el informe de auditoría; devolvió los H1 exactos |
| 2 | OpenCode recupera un documento existente | Misma ejecución, lectura de `research/ai-rag-workspace-audit-recovery.md` | PASS — título H1 correcto |
| 3 | OpenCode crea una sesión de prueba | OpenCode ejecutó `new-session.py --root /tmp/opencode/ai-rag-opencode-test ...` | PASS — creó `session-2026-12-22-004` temporal |
| 4 | Hermes encuentra las mismas instrucciones | `scripts/hermes-ai-rag.sh -z ...` | PASS — enumeró INDEX, CONTEXT, RULES y CONVENTIONS |
| 5 | Hermes recupera la sesión creada | Hermes leyó la sesión temporal de OpenCode | PASS — devolvió `session-2026-12-22-004` y su título |
| 6 | Un agente genera un handoff | OpenCode ejecutó `new-handoff.py --root /tmp/opencode/ai-rag-opencode-test ...` | PASS — creó `handoff-2026-12-22-002` temporal |
| 7 | El otro agente continúa el handoff | Hermes leyó `handoff/2026-12-22-flujo-operativo-multiagente.md` | PASS — devolvió proyecto, objetivo y primera próxima acción |
| 8 | Validador detecta errores intencionales | `python3 /tmp/opencode/ai-rag-validator-test/scripts/validate.py ...` | PASS — falló con 3 errores: ID duplicado, estado inválido y enlace roto |

Nota honesta: Hermes leyó correctamente el handoff real del espacio de trabajo; un intento adicional de leer el handoff temporal en `/tmp` devolvió una respuesta inexacta del modelo local, por lo que no se usó como evidencia. El handoff temporal de OpenCode se verificó directamente en disco. Los hooks globales no se probaron porque no se activaron.

### Salida del validador final

Comando ejecutado desde `~/Documents/AI-RAG`:

```bash
python3 scripts/validate.py
```

```text
Workspace: /home/xizzy/Documents/AI-RAG
Markdown files checked: 50
Document IDs checked: 10
Checks run: 1141
PASS: all checks succeeded
```

### Salida de check-docs

```bash
python3 scripts/check-docs.py --strict
```

```text
OK: sesiones activas y handoffs abiertos tienen las secciones obligatorias.
```

## Limitaciones

- Iniciar agentes en `~/Documents/AI-RAG` no carga `AGENTS.md`; usar los wrappers o la fuente canónica.
- No hay hooks de inicio/fin activos ni escritura automática de sesiones; el protocolo depende de que el agente siga `AGENTS.md` y ejecute los scripts.
- No se modificaron configuraciones globales de OpenCode/Hermes, y no se instalaron plugins ni hooks de Git.
- `validate.py` verifica estructura, metadatos, enlaces y secretos evidentes; no verifica precisión semántica ni encabezados de anclas.
- `check-docs.py` es un recordatorio de secciones y marcadores de plantilla; no juzga la calidad del contenido.
- La sincronización con Obsidian y la aprobación de promociones siguen siendo manuales.
- Los cambios de dotfiles permanecen sin commit; la modificación preexistente de `bash/.bashrc` no se tocó.

## Comandos de mantenimiento

Iniciar agentes con instrucciones cargadas:

```bash
~/Documents/AI-RAG/scripts/opencode-ai-rag.sh
~/Documents/AI-RAG/scripts/hermes-ai-rag.sh
```

Crear sesión y handoff:

```bash
cd ~/Documents/AI-RAG
python3 scripts/new-session.py --title "Título" --project ai-rag --agent opencode --objective "Objetivo"
python3 scripts/new-handoff.py --title "Continuación" --project ai-rag --agent opencode --objective "Objetivo"
```

Validar:

```bash
cd ~/Documents/AI-RAG
python3 scripts/check-docs.py --strict
python3 scripts/validate.py
```

Aplicar cambios de Stow desde la fuente canónica:

```bash
cd ~/dotfiles
stow -v ai-rag
```

Revisar cambios sin preparar ni confirmar:

```bash
cd ~/dotfiles
git status --porcelain -- ai-rag bash/.bashrc
git diff -- ai-rag
```

## Fuentes

- Auditoría y pruebas ejecutadas el 2026-12-22 con OpenCode `2.6.6`, Hermes `1.0.0`, Ollama local `qwen3.5:9b` y GNU Stow.
- Documentación local de Hermes en `~/.hermes/hermes-agent/website/docs/user-guide/features/` y documentación de OpenCode V2 consultada el 2026-12-22.
- [sessions/archive/2026-12-22-flujo-operativo-multiagente.md](../sessions/archive/2026-12-22-flujo-operativo-multiagente.md), [scripts/validate.py](../scripts/validate.py) y [scripts/check-docs.py](../scripts/check-docs.py).
