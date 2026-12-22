# Reglas del conocimiento

## 1. Estado de la información

Todo documento técnico y toda afirmación técnica usan uno de estos valores de estado canónicos:

- `VERIFIED` — respaldado por salida de comandos, pruebas, archivos u otra evidencia confiable observada en una fecha indicada.
- `ASSUMED` — plausible pero no confirmado; debe identificarse como suposición.
- `PROPOSED` — sugerido o planificado pero no implementado ni aceptado.
- `PENDING` — requiere investigación o validación.
- `OBSOLETE` — ya no representa el estado actual; supersedido o histórico.

No mezcles hechos, suposiciones y propuestas sin etiquetarlos.

## 2. Integridad de la documentación

- Un documento tiene un propósito principal.
- Usa el esquema de frontmatter de [CONVENTIONS.md](CONVENTIONS.md) para documentos técnicos.
- Usa fechas ISO 8601 (`YYYY-MM-DD`) y enlaces relativos.
- Incluye fechas al registrar estado cambiante y marca las afirmaciones de "actual" con una fecha de observación.
- Identifica la fuente de las afirmaciones técnicas importantes.
- Los comandos deben especificar contexto de ejecución, verificación y reversión cuando cambian el estado.
- Marca claramente las operaciones destructivas.
- No crees documentos vacíos de relleno ni dupliques contenido existente.
- Los documentos raíz de gobernanza, los `README.md` de navegación y las plantillas están exentos de frontmatter.

## 3. Frontmatter e identidad

- Todo documento técnico tiene un `id` único, `title`, `type`, `status`, `created`, `updated`, `project`, `tags` y `confidence`.
- Los ID siguen el formato de [CONVENTIONS.md](CONVENTIONS.md) y nunca se reutilizan.
- Los ID son únicos en todo el espacio de trabajo.
- `created` se fija una vez; `updated` cambia en ediciones sustantivas.

## 4. Registros de sesión

- Cada sesión de trabajo significativa deja un registro persistente en `sessions/active/` o `sessions/archive/`.
- Una sesión registra identificación, estado inicial, acciones, comandos, archivos modificados, resultados, pruebas, decisiones, problemas/causas raíz, estado final y handoff.
- Una sesión debe separar acciones ejecutadas de acciones sugeridas, comportamiento probado de comportamiento verificado, y hechos de suposiciones.
- Una sesión es evidencia histórica, no conocimiento reutilizable.
- El estado de runtime (`ACTIVE`, `COMPLETED`, `INTERRUPTED`, `NEEDS_REVIEW`) vive en `~/.local/state/ai-rag/` y no se mezcla con el `status` de frontmatter (`VERIFIED`, `ASSUMED`, `PROPOSED`, `PENDING`, `OBSOLETE`).
- El estado de runtime solo refleja eventos o señales observadas; no se declara `INTERRUPTED` por tiempo transcurrido. La inactividad se reporta para revisión humana.
- La captura automática es auxiliar y puede ser parcial: no se afirma salida de comandos, decisiones ni cambios que no estén en la evidencia registrada.
- El trabajo de solo lectura sin cambios persistentes no requiere documento de sesión. Los cambios sin documentar se detectan con `scripts/session-track.py recover`.

## 5. Promoción del conocimiento

- No todo lo que hay en una sesión se convierte en conocimiento permanente. Primero revisa los hallazgos.
- Promueve solo contenido reutilizable en `knowledge/`, `runbooks/`, `decisions/`, `architecture/` o `projects/`.
- Enlaza los documentos promovidos con su sesión y documentos relacionados.
- Actualiza [INDEX.md](INDEX.md) después de la promoción.
- Mantén separados las sesiones, el conocimiento, los runbooks, los ADR y los documentos de proyecto.

## 6. Integridad de las decisiones

- Las decisiones aceptadas no deben reescribirse en silencio.
- Las decisiones que superseden deben referenciar a las anteriores.
- Preserva el motivo de las decisiones importantes y las alternativas consideradas.
- Usa `decisions/ADR-NNNN-titulo-corto.md` para decisiones de arquitectura.

## 7. Seguridad

- Nunca guardes contraseñas, tokens, claves privadas, códigos de recuperación ni credenciales.
- Sanea logs y salida de comandos antes de documentarlos.
- Una entrada de revisión sobre un secreto referencia su ubicación, nunca su valor.
- No publiques detalles privados de infraestructura sin revisión.

## 8. Actualización y supersesión

- Actualiza `updated:` en cada edición sustantiva.
- Nunca reescribas afirmaciones históricas aceptadas: supersédelas con una nota fechada o un nuevo ADR.
- Cuando el contenido se divida, mueva o combine, deja un puntero en la ubicación anterior o márcalo `OBSOLETE`.
- Prefiere editar un documento existente antes que crear un casi duplicado.
- Mantén los documentos legibles; divide por tema cuando superen aproximadamente 300 líneas.

## 9. Promoción y revisión humana

- Los borradores y la investigación pendiente no son conocimiento verificado.
- La investigación debe validarse antes de convertirse en una decisión aceptada o un runbook.
- Usa [handoff/TO-REVIEW.md](handoff/TO-REVIEW.md) para compuertas de revisión, contradicciones, contenido sensible de seguridad y propuestas de renombrado o eliminación.
- Solo un humano puede aprobar una entrada o promoverla al almacenamiento permanente de Obsidian.
- Los agentes pueden crear y completar entradas de revisión, pero no deben moverlas a `handoff/approved/`.

## 10. Validación

- Antes de afirmar que algo está completo, verifica que los archivos obligatorios sean legibles, que no queden symlinks rotos, que el frontmatter parsee, que los ID sean únicos y que los enlaces internos resuelvan.
- Ejecuta `python3 scripts/validate.py` después de cambios estructurales o de documentación.
- Ejecuta `python3 scripts/check-docs.py` para revisar sesiones activas y handoffs antes de cerrar el trabajo.
- Reporta explícitamente los elementos no resueltos o no verificados.

## 11. Niveles de documentación objetiva

- NIVEL 1 — Trivial: sin cambios persistentes en archivos, configuración, código o infraestructura; no requiere sesión formal.
- NIVEL 2 — Técnico: cualquier cambio persistente en archivos, configuración, código o infraestructura; requiere sesión con evidencia, comandos y resultado.
- NIVEL 3 — Proyecto: cambio de estado, alcance o arquitectura de un proyecto, coordinación de varias sesiones o necesidad de continuidad por otro agente; requiere sesión, documento de proyecto actualizado, ADR si hay decisión relevante y handoff operativo.
- Si hay duda entre dos niveles, usa el nivel mayor solo cuando exista el criterio objetivo correspondiente; no crees documentos vacíos por rutina.

## 12. Handoffs operativos

- Un handoff operativo permite que otro agente continúe sin el historial de conversación y se guarda como `handoff/YYYY-MM-DD-<tema>.md` con `status: PENDING` hasta que el trabajo se cierre.
- Debe incluir Proyecto, Objetivo, Estado actual, Cambios realizados, Evidencia, Problemas conocidos, Próximas acciones y Archivos relevantes.
- No reemplaza la cola de revisión humana en [handoff/TO-REVIEW.md](handoff/TO-REVIEW.md) ni autoriza promociones.
- Las sesiones activas y los handoffs abiertos no deben conservar marcadores de plantilla.
