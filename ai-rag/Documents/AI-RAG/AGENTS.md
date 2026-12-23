# AI-RAG — Instrucciones universales para agentes

Espacio de trabajo: `~/Documents/AI-RAG` (fuente canónica de Stow: `~/dotfiles/ai-rag/Documents/AI-RAG/`).

Esta es la memoria técnica persistente y compartida para humanos y agentes de IA (OpenCode, Hermes y herramientas futuras). Es un sistema Markdown portable: no contiene configuración específica de agentes ni depende de una máquina o herramienta concreta. No dependas del historial de chat como único registro del trabajo.

Inicia OpenCode o Hermes desde la fuente canónica `~/dotfiles/ai-rag/Documents/AI-RAG/` o mediante `scripts/opencode-ai-rag.sh` y `scripts/hermes-ai-rag.sh`. Hermes descarta `AGENTS.md` cuando el directorio de trabajo es el destino con symlinks `~/Documents/AI-RAG` porque el archivo resuelto queda fuera del directorio; OpenCode `2.6.6` sí cargó `AGENTS.md` en el destino durante la verificación del 2026-12-22, pero los wrappers se mantienen como vía uniforme de inicio y captura de runtime. El detalle verificado está en [agents/opencode.md](agents/opencode.md) y [agents/hermes.md](agents/hermes.md).

## 1. Leer antes de trabajar

Lee estos archivos en orden:

1. [INDEX.md](INDEX.md) — punto de entrada y mapa actual.
2. [CONTEXT.md](CONTEXT.md) — entorno, herramientas y preferencias de trabajo.
3. [RULES.md](RULES.md) — etiquetas de estado, integridad y reglas de promoción.
4. [CONVENTIONS.md](CONVENTIONS.md) — metadatos, nombres, enlaces y plantillas.
5. Los documentos relevantes de proyecto, arquitectura, decisiones, conocimiento y runbooks para la tarea.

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
4. Decisiones relevantes en `decisions/ADR/`
5. `knowledge/` y `runbooks/`
6. `research/` cuando una pregunta siga abierta
7. `handoff/pending/` solo si hay una transferencia temporal activa

No existe un archivo permanente de sesiones ni de borradores. La evidencia histórica no se conserva como segundo cuerpo documental: los hechos reutilizables se promueven a las ubicaciones definitivas y el estado operativo queda fuera del repositorio.

## 3. Integridad del conocimiento

- Nunca inventes estado de infraestructura, salida de comandos, contenido de archivos ni trabajo completado.
- Etiqueta cada afirmación técnica como `VERIFIED`, `ASSUMED`, `PROPOSED`, `PENDING` u `OBSOLETE`.
- Separa explícitamente hechos, suposiciones y propuestas.
- Cita rutas y evidencia en respuestas y documentos.
- Distingue lo que se ejecutó, lo que se sugirió, lo que se probó y lo que se verificó.
- Nunca afirmes que una operación tuvo éxito sin evidencia del entorno actual.
- Preserva las decisiones históricas; supersede en lugar de reescribir en silencio.
- Un documento canónico por conocimiento: no dupliques; actualiza y enlaza.

## 4. Documentar el trabajo

- Todo documento técnico persistente usa el frontmatter de [CONVENTIONS.md](CONVENTIONS.md). Quedan exentos los documentos raíz de gobernanza, los `README.md` de navegación y las plantillas de `templates/`.
- Los nombres de archivo técnico son `.md` en kebab-case minúscula. Los nombres raíz establecidos (`AGENTS.md`, `INDEX.md`, etc.) no cambian.
- Usa enlaces Markdown relativos con `.md`; nunca wikilinks.
- Nunca guardes contraseñas, tokens, claves privadas ni otros secretos.
- Actualiza `updated:` en ediciones sustantivas y [INDEX.md](INDEX.md) cuando cambie la descubribilidad.
- No crees documentos vacíos de relleno. Crea solo los directorios y archivos que aporten contenido o navegación real.
- El trabajo de solo lectura no requiere documento nuevo. Los cambios persistentes se documentan en la ubicación definitiva que corresponda (proyecto, arquitectura, conocimiento, runbook, decisión).

## 5. Estado de runtime y documentación definitiva

- Los wrappers crean un estado de runtime local por sesión en `~/.local/state/ai-rag/sessions/` (sobrescribible con `AI_RAG_STATE_DIR` o `--state-dir` para pruebas). Está fuera del paquete Stow y es independiente del frontmatter Markdown.
- Estados de runtime: `ACTIVE`, `COMPLETED`, `INTERRUPTED` y `NEEDS_REVIEW`. Solo una señal, un código de salida o una acción explícita justifican `INTERRUPTED` o `NEEDS_REVIEW`; el tiempo transcurrido por sí solo nunca declara una interrupción.
- Los wrappers registran inicio, fin, objetivo cuando existe, archivos modificados por instantánea y estado final. La captura es auxiliar y parcial: no inventa comandos, resultados ni cambios no observados. OpenCode y Hermes usan el mismo mecanismo de instantánea; no hay plugin local ni hooks globales.
- `session-track.py` nunca crea una nota permanente de sesión por ejecución. Al cerrar trabajo significativo, actualiza primero los documentos definitivos y vincula el runtime con `python3 scripts/session-track.py finalize --runtime "<rt>" --doc "<ruta-del-documento>"` o `set-doc`.
- Un handoff temporal solo se crea cuando otro agente o momento debe continuar el trabajo. Vive en `handoff/pending/YYYY-MM-DD-<tema>.md`; no se archiva ni sustituye la documentación definitiva.
- `python3 scripts/session-track.py list` y `show` consultan el runtime; `recover --strict` detecta sesiones inactivas, interrumpidas, cambios sin documentar y handoffs incompletos sin modificar el estado por sí solo.

## 6. Promoción y responsabilidades

Tras cualquier trabajo significativo, promueve solo conocimiento reutilizable y verificado:

1. Identifica hechos, procedimientos o decisiones reutilizables.
2. Actualiza o crea el documento definitivo que corresponda.
3. Enlaza documentos relacionados de forma bidireccional y actualiza [INDEX.md](INDEX.md) si cambia la descubribilidad.
4. Deja `handoff/pending/` solo si hay continuidad temporal real.

| Ubicación | Responsabilidad |
| --- | --- |
| `knowledge/` | Hechos y explicaciones reutilizables; `references/` guarda tablas, especificaciones, matrices, glosarios y resúmenes de consulta permanente, no bibliografía |
| `runbooks/` | Procedimientos accionables y verificados |
| `decisions/ADR/` | Decisiones arquitectónicas o técnicas importantes con contexto, problema, alternativas, decisión, justificación y consecuencias |
| `architecture/` | Estado actual construido, separado en `system/`, `workflows/` y `standards/`; no duplica instrucciones canónicas |
| `projects/` | Intención, alcance y progreso; aporta contexto y enlaza conocimiento genérico en lugar de repetirlo |
| `research/` | Investigaciones abiertas en `research/active/<nombre>/` con fuentes, hipótesis, evidencia, análisis y conclusión |
| `handoff/pending/` | Transferencias temporales entre agentes o momentos; se retiran al cerrar la continuidad |

## 7. Incertidumbre y revisión

- Lo no verificado usa `status: PENDING` o `PROPOSED`, o se registra como hipótesis/evidencia incompleta en una investigación activa. No hay directorio de borradores.
- Los conflictos entre documentos se registran; no se resuelven en silencio. Si hace falta una decisión humana, explica la discrepancia y la evidencia en la respuesta o en un handoff temporal.
- Los agentes pueden crear y actualizar documentación, pero no deben aprobar ni promover por su cuenta contenido sensible, conflictivo o destructivo.
- No hay cola permanente de aprobación ni archivo de handoffs completados: la información importante se integra primero en su documento definitivo.

## 8. Gestión de cambios y protección

- Propón cambios a la arquitectura y a las decisiones aceptadas antes de aplicarlos.
- Actualiza la documentación solo después de que la evidencia respalde el cambio.
- Nunca sobrescribas en silencio decisiones aceptadas; un ADR que supersede referencia al anterior.
- Preserva contenido existente; haz copia de seguridad antes de reparaciones y nunca uses `stow --adopt`.
- El repositorio de dotfiles es la fuente de verdad: edita la fuente de Stow y aplica Stow; no edites a mano copias del destino.
- Mantén los cambios dentro del espacio de trabajo salvo tarea explícita. No modifiques dotfiles no relacionados, configuración de shell ni configuración personal de agentes sin autorización.
- No ejecutes `git add .`, commits ni pushes sin solicitud explícita. No uses comandos destructivos sin respaldo previo.

## 9. Niveles de documentación

| Nivel | Cuándo aplica | Documentación obligatoria |
| --- | --- | --- |
| NIVEL 1 — Trivial | Consultas, lecturas o cambios sin efectos persistentes | Ninguna. No crear archivos. |
| NIVEL 2 — Técnico | Cambia configuración, código, infraestructura o archivos relevantes | Actualizar el documento definitivo afectado (proyecto, arquitectura, conocimiento, runbook o decisión) con evidencia y validación; vincular el runtime con `finalize --doc` o `set-doc`. |
| NIVEL 3 — Proyecto | Inicia, cambia de estado o cierra un proyecto, o implica decisiones arquitectónicas o continuidad entre agentes | Documento de proyecto actualizado + ADR si hay decisión relevante + handoff temporal en `handoff/pending/` solo si otro agente debe continuar. |

## 10. Fin de un trabajo significativo

1. Actualiza los documentos definitivos con comandos reales, archivos, resultados y verificación.
2. Actualiza `updated:`, enlaces y [INDEX.md](INDEX.md) si cambió la descubribilidad.
3. Si corresponde, crea un handoff temporal en `handoff/pending/` con `python3 scripts/new-handoff.py` o `finalize --create-handoff`; completa sus ocho secciones.
4. Vincula el runtime con `python3 scripts/session-track.py finalize --runtime "<rt>" --doc "<ruta>"` (y `--handoff` si aplica).
5. Ejecuta las comprobaciones locales desde la raíz:

```bash
python3 scripts/validate.py
python3 scripts/check-docs.py --strict
python3 scripts/session-track.py recover --strict
```

6. Deja constancia en la respuesta de lo verificado, lo pendiente y las limitaciones.

## 11. Protocolo operativo común

### Inicio

1. Lee [INDEX.md](INDEX.md) y [CONTEXT.md](CONTEXT.md).
2. Identifica proyecto, restricciones y documentos existentes con `rg`.
3. Consulta decisiones, arquitectura, conocimiento y runbooks antes de crear nada.
4. Verifica el estado inicial; no supongas que coincide con la documentación.

### Durante el trabajo

- Registra comandos y cambios importantes en el documento definitivo correspondiente.
- Mantén separados `VERIFIED`, `ASSUMED`, `PROPOSED`, `PENDING` y `OBSOLETE`.
- Prefiere editar el documento existente antes que duplicarlo.
- Verifica antes de promover una afirmación a conocimiento permanente.

### Finalización

- Actualiza la documentación definitiva y enlaza desde [INDEX.md](INDEX.md).
- Registra decisiones nuevas como ADR y procedimientos verificados como runbooks.
- Retira o actualiza handoffs temporales que ya no sean necesarios.
- Ejecuta las validaciones de la sección 10 y revisa el estado Git cuando aplique.

## 12. Automatización y agentes

- [scripts/opencode-ai-rag.sh](scripts/opencode-ai-rag.sh) y [scripts/hermes-ai-rag.sh](scripts/hermes-ai-rag.sh): inician el agente en la fuente canónica y registran estado de runtime con instantánea de archivos.
- [scripts/session-track.py](scripts/session-track.py): crea, actualiza, finaliza, vincula, consulta y recupera estado de runtime; `recover` solo informa salvo `--mark-needs-review`.
- [scripts/new-handoff.py](scripts/new-handoff.py): crea handoffs temporales en `handoff/pending/`.
- [scripts/check-docs.py](scripts/check-docs.py): comprobación de solo lectura de handoffs pendientes.
- [scripts/validate.py](scripts/validate.py): validación estructural, de frontmatter, enlaces, referencias obsoletas, huérfanos, permisos y Stow.
- [agents/opencode.md](agents/opencode.md) y [agents/hermes.md](agents/hermes.md): guías de integración verificadas; no contienen configuración personal de los agentes.
- [architecture/system/workspace.md](architecture/system/workspace.md), [architecture/workflows/documentation.md](architecture/workflows/documentation.md), [knowledge/technical/ai-rag-runtime.md](knowledge/technical/ai-rag-runtime.md) y [runbooks/maintenance/operar-sesiones-runtime.md](runbooks/maintenance/operar-sesiones-runtime.md): estado construido, flujo documental, hechos de runtime y procedimiento operativo.
