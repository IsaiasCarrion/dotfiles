# Registro de cambios de AI-RAG

## v1.6 — 2026-12-22 — Prueba integral y correcciones

- Verificación independiente de recuperación, runtime, agentes, validadores y Stow con estado temporal aislado.
- Corregida la documentación de carga de `AGENTS.md` en OpenCode `2.6.6`: también carga el destino con symlinks; Hermes sigue requiriendo la fuente canónica o el wrapper. La decisión de ADR-0001 se mantiene y se añadió una nota de corrección de contexto.
- `session-track.py list` y `recover` ya no crean directorios de estado cuando se ejecutan en modo de solo lectura; los scripts derivan la fuente canónica de su propia ubicación.
- `validate.py` ampliado con directorios obligatorios, detección de archivos temporales/cachés y comprobación Stow en ambos sentidos.
- Documentación de runtime y scripts actualizada con resultados de la prueba integral.

## v1.5 — 2026-12-22 — Rediseño portable y sin sesiones permanentes

- Jerarquía objetivo con `agents/`, `architecture/{system,workflows}`, `decisions/ADR/`, `handoff/pending/`, `knowledge/{references,technical}`, `projects/development/ai-rag/`, `research/` y `runbooks/maintenance/`.
- Eliminación de configuración específica de agentes en el paquete, notas de borrador, archivo permanente de sesiones, cola de aprobación y handoffs archivados.
- `session-track.py` conserva el estado de runtime externo, finalización, vínculo con documentos definitivos y recuperación; ya no genera notas permanentes de sesión y crea handoffs solo en `handoff/pending/`.
- Wrappers de OpenCode y Hermes unificados en captura por instantánea y cierre de runtime, sin plugin local ni cambios de configuración personal.
- Investigación rediseñada como directorios por estudio con archivos opcionales y trazabilidad de hipótesis, evidencia y conclusiones.
- Validador ampliado con detección de rutas eliminadas, documentos huérfanos, permisos de scripts y consistencia Stow.
- Respaldo previo: `~/backups/ai-rag-redesign-20261222-233131/`.

## v1.4 — 2026-12-22 — Captura de sesiones de runtime

- Estado de runtime local en `~/.local/state/ai-rag/` con estados `ACTIVE`, `COMPLETED`, `INTERRUPTED` y `NEEDS_REVIEW`, separado del frontmatter.
- `session-track.py` para iniciar, capturar actividades, finalizar, vincular documentos, listar y recuperar sesiones.
- Captura local de OpenCode y wrapper de Hermes con marcadores e instantánea de archivos; recuperación sin inferir interrupciones por tiempo.
- Documentación de runtime y pruebas controladas; esta captura específica de OpenCode se retiró en v1.5.

## v1.3 — 2026-12-22 — Flujo operativo multiagente

- Auditoría de carga de instrucciones y mecanismos de integración de OpenCode y Hermes.
- Guías de agentes corregidas: ambos deben iniciarse desde la fuente canónica o mediante wrappers.
- Protocolo operativo común, niveles de documentación y handoffs temporales entre agentes.
- Scripts de handoff, comprobación documental, wrappers y validación estructural.

## v1.2 — 2026-12-22 — Traducción al español

- Traducción al español de todo el contenido Markdown del espacio de trabajo.
- Se mantuvieron los identificadores canónicos de frontmatter, las rutas, los enlaces y los nombres de archivo.

## v1.1 — 2026-12-22 — Recuperación e implementación

- Auditoría del espacio de trabajo, la fuente/destino de Stow y el estado Git de dotfiles.
- Restauración de archivos Markdown regulares en la fuente de Stow y corrección de symlinks del destino.
- Esquema canónico de frontmatter, plantillas, guías de integración de agentes y validador local.
- Actualización de documentos raíz de gobernanza y README de navegación.

## v1.0 — Andamiaje inicial

- Creación del espacio de trabajo de conocimiento.
- Definición de las instrucciones para agentes y reglas de integridad del conocimiento.
- Creación de áreas de proyectos, arquitectura, investigación y runbooks.
- Definición del flujo de promoción a Obsidian.
