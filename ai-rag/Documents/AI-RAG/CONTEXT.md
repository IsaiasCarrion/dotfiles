# Contexto de trabajo

## Entorno

Observado: 2026-12-22

- Estación de trabajo principal: Linux / Omarchy.
- Virtualización: Proxmox VE.
- Entorno de contenedores: DockerLab.
- Documentación: Obsidian y una base de conocimiento Markdown.
- Control de versiones: Git, con dotfiles gestionados por GNU Stow.
- Agentes: OpenCode y Hermes; otros agentes locales o futuros pueden compartir la capa Markdown.

## Hechos del espacio de trabajo

Observado: 2026-12-22

- Ruta del espacio de trabajo: `~/Documents/AI-RAG`.
- Paquete de Stow: `ai-rag`.
- Fuente canónica: `~/dotfiles/ai-rag/Documents/AI-RAG/`.
- Destino de Stow: `~/` (los archivos del paquete aterrizan en `~/Documents/AI-RAG/`).
- Opciones de Stow: `.stowrc` contiene `--no-folding`; nunca uses `stow --adopt`.
- El repositorio de dotfiles es la fuente de verdad para los archivos gestionados. Edita la fuente y luego ejecuta Stow.
- La recuperación es búsqueda determinista en Markdown y enlaces relativos; no se usan bases de datos vectoriales ni embeddings.
- El espacio de trabajo no contiene configuración específica de agentes ni un directorio permanente de sesiones, borradores o configuraciones globales.

## Agentes e instrucciones

Observado: 2026-12-22

- OpenCode `2.6.6`: carga `~/.config/opencode/AGENTS.md` y el `AGENTS.md` del directorio de trabajo. Verificación del 2026-12-22: cargó el `AGENTS.md` de AI-RAG tanto en la fuente canónica como en el destino `~/Documents/AI-RAG` (el symlink resolvió al archivo fuente); una prueba de control en `/tmp` no recibió esas instrucciones. Una comprobación anterior había documentado lo contrario; esta prueba no reprodujo esa limitación.
- Hermes `1.0.0`: busca `.hermes.md`/`HERMES.md`, `AGENTS.override.md`, `AGENTS.md`, `CLAUDE.md` y `.cursorrules`, pero descarta archivos de contexto cuyo destino resuelva fuera del directorio del proyecto; por eso el destino con symlinks no funciona para su autoinyección y sí la fuente canónica.
- Se recomienda iniciar ambos desde `~/dotfiles/ai-rag/Documents/AI-RAG/` o mediante `scripts/opencode-ai-rag.sh` y `scripts/hermes-ai-rag.sh`: es obligatorio para Hermes y aporta una vía uniforme y captura de runtime para OpenCode.
- Los wrappers registran estado de runtime local en `~/.local/state/ai-rag/` (separado de los documentos Markdown y de `~/.local/state/opencode` o `~/.hermes/state.db`). Registran inicio, fin y archivos modificados por instantánea; no capturan acciones individuales por herramienta.
- No se modificaron configuraciones globales de OpenCode ni Hermes ni se activaron hooks o plugins globales. El antiguo plugin local de OpenCode fue retirado del paquete; la captura de ambos agentes es uniforme por instantánea.

## Filosofía de infraestructura

- Preferir soluciones de código abierto.
- Minimizar el consumo innecesario de recursos.
- Preferir configuraciones reproducibles.
- Persistir los datos de las aplicaciones.
- Mantener secretos fuera de la documentación y del control de versiones.
- Documentar los cambios operativos.

## Preferencias de desarrollo

- Preferir implementaciones prácticas.
- Validar antes de desplegar.
- Evitar abstracciones innecesarias.
- Explicar los trade-offs relevantes.
- Preservar las configuraciones que funcionan.

## Confiabilidad del contexto

Este archivo contiene contexto general de trabajo. Los hechos específicos de proyectos e infraestructura deben documentarse en sus archivos respectivos y verificarse de forma independiente. No trates este archivo como evidencia del estado actual de un servicio concreto.
