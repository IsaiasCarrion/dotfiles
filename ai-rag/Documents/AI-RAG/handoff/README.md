# handoff/

## Propósito

Cumple dos funciones separadas: la compuerta de revisión humana antes de la promoción permanente y la continuidad operativa entre agentes. Nada pasa de las notas de trabajo a conocimiento permanente ni a Obsidian sin aprobación humana.

## Contenido

| Elemento | Rol |
| --- | --- |
| [TO-REVIEW.md](TO-REVIEW.md) | Cola activa de candidatos en espera de validación humana, con un esquema de entrada fijo. |
| [approved/](approved/README.md) | Candidatos aprobados por un humano, en espera de promoción o sincronización con Obsidian. |
| `YYYY-MM-DD-<tema>.md` | Handoff operativo entre agentes o momentos de trabajo, con frontmatter `type: handoff` y estado `PENDING` hasta cerrar la continuidad. |

## Qué pertenece aquí

- Candidatos para promoción que necesitan una decisión humana.
- Contradicciones sin resolver entre documentos.
- Contenido relevante para seguridad que debe revisarse antes de registrarse como actual.
- Propuestas para eliminar, fusionar o renombrar un documento existente.
- Handoffs operativos NIVEL 3 o trabajos que otro agente debe continuar sin el historial de conversación.

## Qué no pertenece aquí

- Conocimiento permanente. Los handoffs operativos resumen estado y próximos pasos; el conocimiento reutilizable se promueve a su directorio temático.
- Inserciones completamente verificadas y no controvertidas en un documento existente: esas pueden escribirse directamente con una nota de evidencia.
- Preguntas técnicas abiertas → [research/pending/](../research/pending/README.md).
- Secretos. Una entrada de revisión sobre un secreto referencia su ubicación, nunca su valor.

## Cuándo crear una entrada

Para la cola humana, siempre que [RULES.md](../RULES.md) requiera revisión o cuando un agente no tenga confianza en que una afirmación sea verdadera, actual o segura de publicar. Para un handoff operativo, cuando el trabajo sea NIVEL 3 o cuando otro agente deba continuar sin el chat.

## Estructura

La cola humana sigue el formato de [TO-REVIEW.md](TO-REVIEW.md): asunto, estado, fecha de envío, origen, motivo de revisión, evidencia, incertidumbres, destino propuesto, validación requerida y decisión del revisor. Mueve la entrada completa a `approved/` solo cuando un humano la apruebe.

Los handoffs operativos usan [templates/handoff.md](../templates/handoff.md) o `scripts/new-handoff.py` y deben incluir Proyecto, Objetivo, Estado actual, Cambios realizados, Evidencia, Problemas conocidos, Próximas acciones y Archivos relevantes. No se mueven a `approved/` ni autorizan promociones.

## Handoffs operativos registrados

- [2026-12-22-flujo-operativo-multiagente.md](2026-12-22-flujo-operativo-multiagente.md) — continuación del flujo operativo multiagente de AI-RAG.
- [2026-12-22-continuacion-captura-sesiones.md](2026-12-22-continuacion-captura-sesiones.md) — continuación de la captura de sesiones y estado de runtime.

## Relaciones

Aguas arriba: cualquier directorio puede producir un candidato o handoff. Aguas abajo: `approved/`, luego el directorio permanente y opcionalmente Obsidian. El ciclo de vida está definido en [AGENTS.md](../AGENTS.md) y [RULES.md](../RULES.md).

## Validación requerida

Solo humana para aprobar y promover. Los agentes pueden crear, completar y actualizar entradas en `TO-REVIEW.md` y handoffs operativos; no deben escribir aprobaciones, mover entradas a `approved/` ni promover contenido por su cuenta.
