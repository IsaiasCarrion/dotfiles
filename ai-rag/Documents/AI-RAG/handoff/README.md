# handoff/

Transferencias temporales entre agentes o momentos de trabajo. `handoff/` contiene solo `pending/`: no hay cola de aprobación, archivo de aprobados ni archivo de handoffs completados.

## Qué pertenece aquí

- Un handoff temporal cuando otro agente o momento debe continuar un trabajo sin depender del historial de chat.
- Estado verificado, próximos pasos, problemas conocidos y enlaces a los documentos definitivos relevantes.

## Qué no pertenece aquí

- Conocimiento permanente, decisiones, procedimientos o contexto de proyecto: viven en `knowledge/`, `decisions/ADR/`, `runbooks/`, `architecture/` o `projects/`. El handoff los enlaza, no los sustituye.
- Investigaciones abiertas: viven en `research/active/<nombre>/`.
- Borradores o notas de sesión permanentes.
- Secretos: nunca deben incluirse.

## Estructura y ciclo de vida

- Ruta: `handoff/pending/YYYY-MM-DD-<tema>.md`, con frontmatter `type: handoff` y `status: PENDING`.
- Secciones obligatorias: Proyecto, Objetivo, Estado actual, Cambios realizados, Evidencia, Problemas conocidos, Próximas acciones y Archivos relevantes; ver [templates/handoff.md](../templates/handoff.md).
- Se crea con `python3 scripts/new-handoff.py` o `python3 scripts/session-track.py finalize --create-handoff`; ambos escriben en `handoff/pending/`.
- Al cerrar la continuidad, la información importante se integra primero en el documento definitivo y el handoff se retira o deja de enlazarse. No se mueve a ningún archivo histórico ni autoriza promociones.
- `python3 scripts/check-docs.py --strict` revisa secciones obligatorias y marcadores de plantilla sin completar.
- Ver [handoff/pending/README.md](pending/README.md).
