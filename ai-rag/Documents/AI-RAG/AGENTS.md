# AI-RAG — Instrucciones universales para agentes

Espacio de trabajo: `~/Documents/AI-RAG` (fuente canónica de Stow: `~/dotfiles/ai-rag/Documents/AI-RAG/`).

Esta es la memoria técnica persistente y compartida para humanos y agentes de IA (OpenCode, Hermes y herramientas futuras). No dependas del historial de chat como único registro del trabajo.

Inicia OpenCode o Hermes desde la fuente canónica `~/dotfiles/ai-rag/Documents/AI-RAG/` (o mediante `scripts/opencode-ai-rag.sh` y `scripts/hermes-ai-rag.sh`). Ambos agentes ignoran `AGENTS.md` cuando el directorio de trabajo es el destino con symlinks `~/Documents/AI-RAG`, porque el archivo resuelto queda fuera del directorio de trabajo. Esta limitación está verificada en [agents/opencode.md](agents/opencode.md) y [agents/hermes.md](agents/hermes.md).

## 1. Leer antes de trabajar

Lee estos archivos en orden:

1. [INDEX.md](INDEX.md) — punto de entrada y mapa actual del espacio de trabajo.
2. [CONTEXT.md](CONTEXT.md) — entorno, herramientas y preferencias de trabajo.
3. [RULES.md](RULES.md) — etiquetas de estado, reglas de integridad y flujo de promoción.
4. [CONVENTIONS.md](CONVENTIONS.md) — esquema de metadatos, nombres, enlaces y plantillas.
5. Los documentos relevantes de proyecto, arquitectura, decisiones y runbooks para la tarea.

Después busca antes de crear algo nuevo. Desde la raíz del espacio de trabajo:

```bash
rg -n "<palabra-clave>" --glob '*.md'
rg -n '^id:|^type:|^status:|^project:' --glob '*.md'
```

## 2. Orden de recuperación

Usa búsqueda determinista en el sistema de archivos; no se requiere base de datos vectorial.

1. `INDEX.md`
2. `CONTEXT.md`
3. Documentos relevantes de `projects/` y `architecture/`
4. Decisiones relevantes en `decisions/` (ADR)
5. `knowledge/` y `runbooks/`
6. `research/` cuando una pregunta siga abierta
7. `sessions/` cuando se necesite evidencia histórica o comandos previos

## 3. Integridad del conocimiento

- Nunca inventes estado de infraestructura, salida de comandos, contenido de archivos ni trabajo completado.
- Etiqueta cada afirmación técnica como `VERIFIED`, `ASSUMED`, `PROPOSED`, `PENDING` u `OBSOLETE`.
- Separa explícitamente hechos, suposiciones y propuestas.
- Cita rutas de origen y evidencia en respuestas y documentos.
- Distingue lo que se ejecutó, lo que solo se sugirió, lo que se probó y lo que se verificó.
- Nunca afirmes que una operación tuvo éxito sin evidencia del entorno actual.
- Preserva las decisiones históricas; supersede en lugar de reescribir en silencio.
- No dupliques un documento existente. Actualízalo y enlaza material relacionado.

## 4. Documentar el trabajo

- Todo documento técnico persistente dentro de un directorio temático usa el esquema YAML de frontmatter de [CONVENTIONS.md](CONVENTIONS.md). Los archivos raíz de gobernanza, los `README.md` de navegación y `templates/` están exentos.
- Los nuevos nombres de archivo técnico son `.md` en kebab-case minúscula. Los nombres raíz establecidos (`AGENTS.md`, `INDEX.md`, etc.) no cambian.
- Usa enlaces Markdown relativos que incluyan `.md`; nunca uses wikilinks.
- Nunca guardes contraseñas, tokens, claves privadas, códigos de recuperación ni otros secretos.
- Actualiza `updated:` en ediciones sustantivas y actualiza [INDEX.md](INDEX.md) cuando cambie la descubribilidad.
- No crees documentos vacíos de relleno solo para completar un directorio.

## 5. Registros de sesión

Los niveles de documentación de la sección 12 determinan cuándo se crea una sesión. Cuando corresponde documentar trabajo técnico o de proyecto:

- Créala con `python3 scripts/new-session.py --title "<título>" --project <slug> --agent <agente> --objective "<objetivo>"`; el script asigna el ID libre, crea el archivo en `sessions/active/` y aplica Stow. Completa la información real y no dejes marcadores de plantilla.
- Mientras el trabajo está en curso: `sessions/active/YYYY-MM-DD-<tema>.md`.
- Al finalizar: muévelo a `sessions/archive/YYYY-MM-DD-<tema>.md` y actualiza los enlaces.
- Usa [templates/session.md](templates/session.md) y el formato de ID `session-YYYY-MM-DD-NNN`.
- Registra: identificación, estado inicial, trabajo realizado con comandos, resultados/validación, decisiones, problemas/causas raíz, estado final, tareas pendientes y handoff.
- Las sesiones son evidencia histórica. No trates una sesión como conocimiento reutilizable permanente.

### Estado de runtime y captura

- Los wrappers crean un estado de runtime local por sesión en `~/.local/state/ai-rag/sessions/` (sobrescribible con `AI_RAG_STATE_DIR` para pruebas). Este estado es independiente del frontmatter `status` de los documentos Markdown y no se versiona.
- Estados de runtime: `ACTIVE`, `COMPLETED`, `INTERRUPTED` y `NEEDS_REVIEW`. Solo una señal, un código de salida o una acción explícita justifican `INTERRUPTED` o `NEEDS_REVIEW`; el tiempo transcurrido por sí solo nunca declara una interrupción.
- OpenCode captura acciones de herramientas mediante el plugin local `.opencode/plugins/ai-rag-session.ts`; Hermes registra inicio, fin y archivos modificados por instantánea desde el wrapper. La captura es evidencia auxiliar: no inventa comandos, resultados ni cambios no observados.
- La documentación Markdown es opcional para trabajo de solo lectura (NIVEL 1). Al cerrar trabajo significativo (NIVEL 2 o 3), finaliza el runtime con `python3 scripts/session-track.py finalize --runtime "<rt>" --title "<título>" --objective "<objetivo>" --create-doc [--create-handoff ...]` o vincula los documentos creados con `new-session.py`/`new-handoff.py`. Si mueves la sesión a `sessions/archive/`, actualiza el vínculo con `python3 scripts/session-track.py set-doc --runtime "<rt>" --doc "sessions/archive/<archivo>.md"`.
- `python3 scripts/session-track.py list` lista las sesiones de runtime y `python3 scripts/session-track.py recover --strict` detecta sesiones inactivas, interrumpidas, cambios sin documentar y handoffs incompletos sin modificar el estado por sí solo.

## 6. Promoción del conocimiento

Tras una sesión, revisa los hallazgos y promueve solo conocimiento reutilizable:

1. El registro de sesión captura lo que ocurrió.
2. Identifica hechos, procedimientos o decisiones reutilizables.
3. Crea o actualiza `knowledge/`, `runbooks/`, `architecture/`, `decisions/` o `projects/`.
4. Enlaza documentos relacionados de forma bidireccional con `related:` y enlaces Markdown.
5. Actualiza [INDEX.md](INDEX.md) y [handoff/TO-REVIEW.md](handoff/TO-REVIEW.md) cuando se requiera revisión humana.

Las responsabilidades permanecen separadas:

| Ubicación | Responsabilidad |
| --- | --- |
| `sessions/` | Evidencia histórica de una sesión de trabajo |
| `knowledge/` | Hechos y explicaciones reutilizables |
| `runbooks/` | Procedimientos accionables y verificados |
| `decisions/` | ADR: decisión, razonamiento, alternativas y estado |
| `architecture/` | Estado actual construido de los sistemas |
| `projects/` | Intención, alcance y progreso del proyecto |
| `research/` | Investigaciones abiertas y hallazgos validados |
| `handoff/` | Cola de revisión humana antes de la promoción |

## 7. Incertidumbre y revisión

- La información no verificada va en `drafts/` o `research/pending/` con `status: PENDING` o `PROPOSED`.
- Los conflictos entre documentos se registran, no se resuelven en silencio; se envían a `handoff/TO-REVIEW.md` cuando se necesita una decisión humana.
- Los agentes pueden agregar y actualizar entradas en `handoff/TO-REVIEW.md`; no deben aprobar ni promover entradas por su cuenta.

## 8. Gestión de cambios

- Propón cambios a la arquitectura y a las decisiones aceptadas antes de aplicarlos.
- Actualiza la documentación solo después de que la evidencia respalde el cambio.
- Nunca sobrescribas en silencio decisiones aceptadas. Un ADR que supersede debe referenciar al anterior.
- Preserva el contenido existente del usuario; haz copia de seguridad antes de reparaciones y nunca uses `stow --adopt`.
- El repositorio de dotfiles es la fuente de verdad para los archivos gestionados. Edita la fuente de Stow y luego ejecuta Stow; no edites a mano las copias del destino.

## 9. Protección del espacio de trabajo

- Mantén los cambios dentro del espacio de trabajo salvo que la tarea requiera explícitamente lo contrario.
- No modifiques dotfiles no relacionados ni la configuración de shell.
- No ejecutes `git add .`; prepara solo archivos específicos cuando se solicite.
- Sin comandos destructivos sin justificación previa y copia de seguridad.
- Estas instrucciones no reemplazan los permisos del sistema operativo.

## 10. Fin de una sesión sustantiva

1. Completa el registro de sesión con comandos reales, resultados y verificación.
2. Actualiza los documentos afectados de proyecto, arquitectura, decisiones, conocimiento o runbooks.
3. Agrega candidatos de promoción a [handoff/TO-REVIEW.md](handoff/TO-REVIEW.md) si es necesario.
4. Actualiza [INDEX.md](INDEX.md) si cambió el mapa de documentos.
5. Ejecuta el validador local cuando esté disponible:

```bash
python3 ~/Documents/AI-RAG/scripts/validate.py
```

6. Deja un handoff conciso en el registro de sesión: próximos pasos, archivos relevantes, dependencias y preguntas abiertas.
7. Si el trabajo debe continuar en otro agente o momento, crea un handoff operativo con `python3 scripts/new-handoff.py` y completa sus ocho secciones obligatorias.
8. Finaliza o vincula la sesión de runtime con `scripts/session-track.py finalize` y ejecuta `python3 scripts/session-track.py recover --strict` para detectar cambios sin documentar o handoffs incompletos.
9. Ejecuta `python3 scripts/check-docs.py` para detectar sesiones activas o handoffs incompletos.

## 11. Protocolo operativo común

### Inicio

1. Lee [INDEX.md](INDEX.md) y [CONTEXT.md](CONTEXT.md).
2. Identifica el proyecto y las restricciones aplicables.
3. Busca decisiones, conocimiento, arquitectura y runbooks existentes antes de crear documentos nuevos:

```bash
rg -n "<palabra-clave>" --glob '*.md'
rg -n '^id:|^type:|^status:|^project:' --glob '*.md'
```

4. Consulta sesiones anteriores cuando necesites evidencia histórica o comandos ya probados.
5. Registra el estado inicial verificado; no supongas que el entorno coincide con la documentación.

### Durante el trabajo

- Registra cambios importantes y comandos relevantes con su resultado real.
- Mantén separados hechos verificados (`VERIFIED`), suposiciones (`ASSUMED`), propuestas (`PROPOSED`) y pendientes (`PENDING`).
- Anota archivos modificados y evidencia de pruebas.
- Actualiza el documento existente en lugar de duplicarlo.
- Verifica los datos antes de promoverlos a conocimiento permanente.

### Finalización

- Crea o completa el registro de sesión cuando el trabajo lo requiera.
- Actualiza documentos existentes solo cuando haya cambios verificados.
- Registra decisiones nuevas como ADR y promueve conocimiento reutilizable.
- Actualiza [INDEX.md](INDEX.md) solo cuando cambie la descubribilidad.
- Deja un handoff claro para continuar sin depender del historial de chat.

## 12. Niveles de documentación

| Nivel | Cuándo aplica | Documentación obligatoria |
| --- | --- | --- |
| NIVEL 1 — Trivial | Consultas simples, explicaciones breves o lecturas sin cambios persistentes | Ninguna sesión formal. No crear archivos. |
| NIVEL 2 — Técnico | Cambia configuración, código, infraestructura o archivos relevantes, o se ejecuta un procedimiento con efectos persistentes | Registro de sesión con comandos, archivos, resultados, problemas y validación. |
| NIVEL 3 — Proyecto | Inicia, cambia de estado o cierra un proyecto; involucra decisiones arquitectónicas o coordinación entre varias sesiones o agentes | Sesión + actualización del documento de proyecto + ADR si hay decisión relevante + handoff operativo. |

Criterios objetivos para evitar documentación excesiva:

- Si no se modificó ningún archivo persistente ni configuración, es NIVEL 1.
- Si se modificó al menos un archivo del espacio de trabajo, código, configuración o infraestructura, es al menos NIVEL 2.
- Si el trabajo cambia el alcance, estado o arquitectura de un proyecto, o debe continuar otro agente, es NIVEL 3.
- Una prueba menor sin cambios persistentes no requiere sesión; una prueba que valida trabajo real se registra en la sesión correspondiente.
- Un handoff operativo solo es obligatorio en NIVEL 3 o cuando otro agente debe continuar el trabajo; la sección Handoff de la sesión sigue siendo obligatoria en NIVEL 2.

## 13. Handoffs operativos y automatización

Los handoffs operativos viven fuera de la cola de revisión humana, en `handoff/YYYY-MM-DD-<tema>.md`, y usan [templates/handoff.md](templates/handoff.md) con estas secciones obligatorias: Proyecto, Objetivo, Estado actual, Cambios realizados, Evidencia, Problemas conocidos, Próximas acciones y Archivos relevantes. `handoff/TO-REVIEW.md` sigue siendo exclusivamente la compuerta de revisión humana.

Automatizaciones disponibles (Python estándar y Bash, sin servicios ni dependencias nuevas):

- `scripts/new-session.py` y `scripts/new-handoff.py`: crean documentos numerados y aplican Stow desde la fuente canónica.
- `scripts/session-track.py`: crea, actualiza, finaliza y recupera el estado de runtime; `list` y `show` consultan; `recover` solo informa salvo `--mark-needs-review`.
- `scripts/check-docs.py`: recordatorio de solo lectura sobre sesiones activas y handoffs incompletos; `--strict` devuelve código 1.
- `scripts/validate.py`: validación estructural completa.
- `scripts/opencode-ai-rag.sh` y `scripts/hermes-ai-rag.sh`: inician el agente en la fuente canónica para cargar `AGENTS.md` y registran el estado de runtime de la sesión.
- OpenCode usa el plugin local `.opencode/plugins/ai-rag-session.ts`; no se modificó `~/.config/opencode/`. Hermes limita la captura al wrapper porque sus plugins de proyecto no se cargan y no se editaron `~/.hermes/config.yaml` ni hooks globales.
- Informe de auditoría, diseño y pruebas: [research/ai-rag-session-capture.md](research/ai-rag-session-capture.md).
