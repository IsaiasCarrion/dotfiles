# templates/

Plantillas canónicas para documentos técnicos persistentes. Reemplaza cada marcador antes de guardar; estos archivos están exentos de la validación de frontmatter y de la detección de huérfanos.

| Plantilla | Tipo de documento |
| --- | --- |
| [decision.md](decision.md) | Registro de decisión de arquitectura (ADR) |
| [architecture.md](architecture.md) | Documento de arquitectura del estado construido |
| [knowledge.md](knowledge.md) | Conocimiento reutilizable y referencias de consulta |
| [research.md](research.md) | Conclusión o nota técnica de una investigación |
| [runbook.md](runbook.md) | Procedimiento operativo verificado |
| [project.md](project.md) | Documento de proyecto |
| [handoff.md](handoff.md) | Handoff temporal entre agentes en `handoff/pending/` |

El esquema y las reglas de nombres están en [CONVENTIONS.md](../CONVENTIONS.md). Los handoffs temporales se crean con `scripts/new-handoff.py` o `session-track.py finalize --create-handoff`; su destino es `handoff/pending/`.
