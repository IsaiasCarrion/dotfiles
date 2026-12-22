# Registro de cambios de AI-RAG

## v1.4 — 2026-12-22 — Captura confiable de sesiones

- Estado de runtime local en `~/.local/state/ai-rag/` con estados `ACTIVE`, `COMPLETED`, `INTERRUPTED` y `NEEDS_REVIEW`, separado del frontmatter.
- Script `session-track.py` para iniciar, capturar actividades, finalizar, vincular documentos, listar y recuperar sesiones.
- Plugin local de OpenCode `.opencode/plugins/ai-rag-session.ts` para captura de herramientas y eventos de ejecución.
- Wrappers actualizados con contexto, marcadores e instantánea de archivos; Hermes mantiene captura por sesión sin hooks globales.
- Recuperación de sesiones incompletas sin inferir interrupciones por tiempo y sin exigir documentación en trabajo de solo lectura.
- Informe `research/ai-rag-session-capture.md`, registro de sesión, handoff de continuación y guías actualizadas.

## v1.3 — 2026-12-22 — Flujo operativo multiagente

- Auditoría verificada de carga de instrucciones y mecanismos de hooks de OpenCode y Hermes.
- Corrección de las guías de agentes: ambos deben iniciarse desde la fuente canónica o mediante wrappers.
- Protocolo operativo común de inicio, trabajo y finalización, con tres niveles de documentación.
- Scripts `new-session.py`, `new-handoff.py`, `check-docs.py`, `opencode-ai-rag.sh` y `hermes-ai-rag.sh`.
- Plantilla y flujo de handoffs operativos entre agentes, separados de la cola de revisión humana.
- Documento de proyecto AI-RAG, ADR de inicio desde la fuente canónica e informe operativo.

## v1.2 — 2026-12-22 — Traducción al español

- Traducción al español de todo el contenido Markdown del espacio de trabajo.
- Se mantuvieron los identificadores canónicos de frontmatter, las rutas, los enlaces y los nombres de archivo.

## v1.1 — 2026-12-22 — Recuperación e implementación

- Auditoría del espacio de trabajo, la fuente/destino de Stow y el estado Git de dotfiles.
- Restauración de 23 archivos Markdown regulares en la fuente de Stow que el commit `3f9ea9e` había reemplazado por symlinks autorreferenciales.
- Reemplazo de 5 copias regulares independientes en el destino por symlinks correctos de Stow.
- Copia de seguridad previa a la reparación en `~/backups/ai-rag-20261222-011113/`.
- Incorporación de esquema canónico de frontmatter, plantillas, flujo de sesiones, guías de integración de agentes y script de validación.
- Actualización de documentos raíz de gobernanza y README de navegación de directorios.
- Incorporación de un registro de sesión real y un informe detallado de implementación.

## v1.0 — Andamiaje inicial

- Creación del espacio de trabajo de conocimiento.
- Definición de las instrucciones para agentes y reglas de integridad del conocimiento.
- Creación de áreas de proyectos, arquitectura, investigación y runbooks.
- Definición del flujo de promoción a Obsidian.
