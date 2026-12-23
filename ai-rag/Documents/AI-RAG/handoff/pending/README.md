# handoff/pending/

Handoffs temporales en curso. No es un archivo histórico ni una cola de aprobación.

- Nombra los archivos `YYYY-MM-DD-<tema>.md` con frontmatter `type: handoff`, `status: PENDING` y las ocho secciones de [templates/handoff.md](../../templates/handoff.md).
- La información importante debe estar primero en su documento definitivo (`projects/`, `architecture/`, `knowledge/`, `runbooks/` o `decisions/ADR/`); este handoff solo facilita la continuidad.
- Al cerrar la continuidad, retira el handoff o actualiza su estado y deja de enlazarlo; no lo archives.
- Completa los marcadores antes de cerrar y valida con `python3 scripts/check-docs.py --strict`.

No hay handoffs pendientes registrados actualmente.
