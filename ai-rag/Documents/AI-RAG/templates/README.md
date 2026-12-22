# templates/

Plantillas canónicas para documentos técnicos persistentes. Reemplaza cada marcador antes de guardar; estos archivos están exentos de la validación de frontmatter.

| Plantilla | Tipo de documento |
| --- | --- |
| [session.md](session.md) | Registro de sesión (estructura obligatoria) |
| [decision.md](decision.md) | Registro de decisión de arquitectura |
| [knowledge.md](knowledge.md) | Conocimiento reutilizable |
| [research.md](research.md) | Nota de investigación |
| [runbook.md](runbook.md) | Procedimiento operativo |
| [project.md](project.md) | Documento de proyecto |
| [handoff.md](handoff.md) | Handoff operativo entre agentes |

El esquema y las reglas de nombres están en [CONVENTIONS.md](../CONVENTIONS.md). Los handoffs operativos se crean con `scripts/new-handoff.py`; las entradas de la cola de revisión humana usan el formato de [handoff/TO-REVIEW.md](../handoff/TO-REVIEW.md).
