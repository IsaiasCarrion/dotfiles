# Reglas del conocimiento

## 1. Estado de la información

Todo documento técnico y toda afirmación técnica usan uno de estos valores de estado canónicos:

- `VERIFIED` — respaldado por salida de comandos, pruebas, archivos u otra evidencia confiable observada en una fecha indicada.
- `ASSUMED` — plausible pero no confirmado; debe identificarse como suposición.
- `PROPOSED` — sugerido o planificado pero no implementado ni aceptado.
- `PENDING` — requiere investigación o validación.
- `OBSOLETE` — ya no representa el estado actual; supersedido o histórico.

No mezcles hechos, suposiciones y propuestas sin etiquetarlos. Los estados de documento son independientes de los estados de runtime de la sección 13.

## 2. Integridad de la documentación

- Un documento tiene un propósito principal y una única ubicación canónica.
- Usa el esquema de frontmatter de [CONVENTIONS.md](CONVENTIONS.md) para documentos técnicos; los documentos raíz, `README.md` y `templates/` están exentos.
- Usa fechas ISO 8601 (`YYYY-MM-DD`) y enlaces relativos con extensión `.md`.
- Marca las afirmaciones de estado actual con una fecha `Observado:`.
- Identifica la fuente de las afirmaciones técnicas importantes.
- Los comandos que cambian estado indican contexto, verificación y reversión.
- Marca claramente las operaciones destructivas.
- No crees documentos vacíos de relleno ni dupliques contenido existente.
- No inventes contenido de proyecto para llenar una estructura opcional.

## 3. Frontmatter e identidad

- Todo documento técnico tiene un `id` único, `title`, `type`, `status`, `created`, `updated`, `project`, `tags` y `confidence`.
- Los ID siguen los formatos de [CONVENTIONS.md](CONVENTIONS.md) y nunca se reutilizan.
- Los ID son únicos en todo el espacio de trabajo.
- `created` se fija una vez; `updated` cambia en ediciones sustantivas.

## 4. Conocimiento sin sesiones permanentes

- No existe un directorio permanente de sesiones ni un registro de sesión por ejecución.
- Los hechos reutilizables, procedimientos, decisiones y contexto de proyecto se escriben directamente en su ubicación definitiva.
- La información incompleta usa `status: PENDING` o `PROPOSED` en su documento definitivo, o una investigación activa en `research/active/<nombre>/`.
- No existe un directorio de borradores; no crees notas temporales fuera de `handoff/pending/` o de una investigación activa.
- El estado de runtime (`ACTIVE`, `COMPLETED`, `INTERRUPTED`, `NEEDS_REVIEW`) vive fuera del repositorio, en `~/.local/state/ai-rag/` por defecto, y no se mezcla con el `status` de frontmatter.
- La captura automática es auxiliar y parcial: no se afirma salida de comandos, decisiones ni cambios que no estén en la evidencia registrada.
- El trabajo de solo lectura no requiere documento nuevo. Los cambios sin documentar se detectan con `scripts/session-track.py recover`.

## 5. Promoción del conocimiento

- Identifica hechos, procedimientos o decisiones reutilizables antes de cerrar un trabajo.
- Promueve contenido reutilizable en `knowledge/`, `runbooks/`, `decisions/ADR/`, `architecture/` o `projects/`.
- Enlaza el documento definitivo con los documentos relacionados; no guardes una sesión como segundo relato del mismo cambio.
- Actualiza [INDEX.md](INDEX.md) después de la promoción cuando cambie la descubribilidad.
- Mantén separadas las responsabilidades: conocimiento, runbooks, ADR, arquitectura, proyectos, investigación y handoffs temporales.

## 6. Decisiones e integridad histórica

- Las decisiones aceptadas no se reescriben en silencio; las que superseden deben referenciar a la anterior.
- Preserva el motivo de las decisiones importantes y las alternativas consideradas.
- Los ADR se guardan en `decisions/ADR/ADR-NNNN-titulo-corto.md` e incluyen contexto, problema, alternativas, decisión, justificación y consecuencias.
- Cuando el contenido se divida, mueva o combine, actualiza enlaces y deja un puntero solo si la ubicación anterior sigue existiendo; no recrees directorios eliminados para conservar punteros.

## 7. Seguridad

- Nunca guardes contraseñas, tokens, claves privadas, códigos de recuperación ni credenciales.
- Sanea logs y salida de comandos antes de documentarlos.
- No publiques detalles privados de infraestructura sin revisión.
- Los agentes no modifican configuraciones personales ni secretos de otras herramientas como parte del trabajo documental.

## 8. Actualización

- Actualiza `updated:` en cada edición sustantiva.
- Prefiere editar un documento existente antes que crear un casi duplicado.
- Mantén los documentos legibles; divide por tema cuando superen aproximadamente 300 líneas.
- Actualiza `related:` y los enlaces del cuerpo al mover un documento.
- Un `README.md` de navegación enlaza los documentos reales de su área; si un área no tiene contenido, no crees un README vacío.

## 9. Revisión humana y conflictos

- La investigación debe validarse antes de convertirse en una decisión aceptada o un runbook.
- Los conflictos entre documentos se registran con la evidencia disponible y no se resuelven en silencio.
- Si se requiere una decisión humana, explica la discrepancia y la evidencia; puedes usar un handoff temporal en `handoff/pending/` para la continuidad, pero no promuevas ni borres contenido sensible por tu cuenta.
- No hay una cola permanente de aprobación ni un archivo de handoffs completados. La información importante se integra primero en el documento definitivo correspondiente.
- Los agentes no deben aprobar por su cuenta cambios destructivos, sensibles o que contradigan una decisión aceptada.

## 10. Validación

- Antes de afirmar que algo está completo, verifica que los archivos obligatorios sean legibles, que no queden symlinks rotos, que el frontmatter parsee, que los ID sean únicos, que los enlaces resuelvan y que no queden referencias a rutas eliminadas.
- Ejecuta `python3 scripts/validate.py` después de cambios estructurales o de documentación.
- Ejecuta `python3 scripts/check-docs.py --strict` para revisar handoffs pendientes.
- Ejecuta `python3 scripts/session-track.py recover --strict` para revisar sesiones de runtime.
- Reporta explícitamente los elementos no resueltos o no verificados.

## 11. Niveles de documentación

- NIVEL 1 — Trivial: sin cambios persistentes en archivos, configuración, código o infraestructura; no requiere documento ni sesión formal.
- NIVEL 2 — Técnico: cualquier cambio persistente en archivos, configuración, código o infraestructura; requiere actualizar el documento definitivo afectado con evidencia, comandos y resultado, y vincular el runtime cuando corresponda.
- NIVEL 3 — Proyecto: cambio de estado, alcance o arquitectura de un proyecto, coordinación entre agentes o necesidad de continuidad; requiere actualizar el documento de proyecto, ADR si hay decisión relevante y handoff temporal en `handoff/pending/` solo si otro agente debe continuar.
- Si hay duda entre dos niveles, usa el nivel mayor solo cuando exista el criterio objetivo correspondiente; no crees documentos vacíos por rutina.

## 12. Handoffs temporales

- Un handoff permite que otro agente continúe sin el historial de conversación y vive en `handoff/pending/YYYY-MM-DD-<tema>.md` con `status: PENDING`.
- Es una transferencia temporal, no documentación permanente: la información importante se escribe primero en `projects/`, `architecture/`, `knowledge/`, `runbooks/` o `decisions/ADR/`.
- Debe incluir Proyecto, Objetivo, Estado actual, Cambios realizados, Evidencia, Problemas conocidos, Próximas acciones y Archivos relevantes.
- No se archiva al completarse; cuando el trabajo continúa o se cierra, se actualiza el documento definitivo y se retira o se deja de enlazar el handoff obsoleto.
- Los handoffs abiertos no deben conservar marcadores de plantilla sin completar.

## 13. Estado de runtime

- Ubicación por defecto: `~/.local/state/ai-rag/` (`AI_RAG_STATE_DIR` o `--state-dir` para pruebas). No es parte del paquete Stow ni de la fuente Markdown.
- Cada sesión de runtime es un JSON atómico en `sessions/<runtime-id>.json`, con ID `rt-YYYYMMDDTHHMMSSZ-<sufijo>`, agente, proyecto, espacio de trabajo, marcas de tiempo, estado de runtime, archivos modificados y vínculos opcionales a documentos definitivos y a un handoff pendiente.
- Estados de runtime: `ACTIVE`, `COMPLETED`, `INTERRUPTED` y `NEEDS_REVIEW`. Son distintos del `status` de frontmatter de la sección 1.
- Solo una señal, un código de salida o una acción explícita justifican `INTERRUPTED` o `NEEDS_REVIEW`. La inactividad se informa para revisión humana y nunca se convierte por sí sola en interrupción.
- Los wrappers registran inicio, fin y archivos modificados por instantánea. La captura no guarda la salida completa de comandos ni crea documentos Markdown.
- `session-track.py finalize --create-handoff` solo escribe en `handoff/pending/`; `finalize --doc` y `set-doc` vinculan un documento definitivo existente.

## 14. Investigación

- Cada investigación es un directorio bajo `research/active/<nombre>/` con los archivos opcionales que aporten valor: `README.md`, `sources.md`, `hypotheses.md`, `experiments/`, `evidence/`, `analysis.md` y `conclusion.md`.
- Distingue hipótesis, observaciones, interpretación y conclusiones; enlaza fuentes y evidencia.
- Una investigación completada puede moverse a `research/archive/<nombre>/`; las conclusiones útiles se promueven a `knowledge/`, `projects/`, `runbooks/`, `architecture/` o `decisions/ADR/` y se enlaza la investigación como fundamento.
- Las fuentes externas pertenecen a la investigación que las usa; `knowledge/references/` es material permanente de consulta, no bibliografía.

## 15. Stow y control de versiones

- Edita archivos en la fuente de Stow: `~/dotfiles/ai-rag/Documents/AI-RAG/`.
- Aplica los enlaces con GNU Stow desde `~/dotfiles` usando el paquete `ai-rag`; `.stowrc` establece `--no-folding`.
- Nunca uses `stow --adopt`. Nunca ejecutes `git add .`; prepara solo archivos específicos cuando se solicite.
- No modifiques dotfiles no relacionados ni la configuración de shell o de agentes como parte del trabajo de la base de conocimiento.
