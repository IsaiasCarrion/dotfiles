# sessions/

Evidencia histórica de sesiones de trabajo significativas. Las sesiones no son conocimiento permanente; son la evidencia desde la cual se promueve conocimiento.

| Subdirectorio | Significado |
| --- | --- |
| [active/](active/README.md) | Registros de sesiones en curso |
| [archive/](archive/README.md) | Sesiones completadas |

Usa [templates/session.md](../templates/session.md) o `scripts/new-session.py`. Los ID de sesión siguen `session-YYYY-MM-DD-NNN`; los nombres de archivo siguen `YYYY-MM-DD-<tema>.md`. Crea sesiones solo cuando el nivel de documentación sea NIVEL 2 o NIVEL 3; consulta [AGENTS.md](../AGENTS.md).

El estado de runtime de cada sesión (estados `ACTIVE`, `COMPLETED`, `INTERRUPTED`, `NEEDS_REVIEW`) se guarda aparte en `~/.local/state/ai-rag/` y se consulta con `python3 scripts/session-track.py list` y `recover --strict`; no sustituye el frontmatter `status` ni los registros Markdown. Al archivar una sesión vinculada, actualiza el vínculo con `session-track.py set-doc`.

## Sesiones archivadas

- [2026-12-22-ai-rag-audit-recovery.md](archive/2026-12-22-ai-rag-audit-recovery.md) — auditoría, recuperación e implementación del espacio de trabajo AI-RAG.
- [2026-12-22-spanish-translation.md](archive/2026-12-22-spanish-translation.md) — traducción al español de la documentación Markdown.
- [2026-12-22-flujo-operativo-multiagente.md](archive/2026-12-22-flujo-operativo-multiagente.md) — flujo operativo, integración de agentes, automatización y handoffs.
- [2026-12-22-captura-sesiones-runtime.md](archive/2026-12-22-captura-sesiones-runtime.md) — captura confiable de sesiones, estado de runtime y recuperación.
