# architecture/

Estado actual construido de sistemas y flujos. Los hechos aquí describen lo que existe ahora y llevan una fecha de observación; el razonamiento histórico vive en [decisions/](../decisions/README.md) y los procedimientos en [runbooks/](../runbooks/README.md).

| Subdirectorio | Responsabilidad | Documentos |
| --- | --- | --- |
| `system/` | Componentes, límites y estructura construida | [workspace.md](system/workspace.md) |
| `workflows/` | Flujos operativos y documentales vigentes | [documentation.md](workflows/documentation.md) |
| `standards/` | Solo estándares técnicos construidos que no dupliquen gobernanza | Se creará cuando exista contenido propio; los estándares canónicos están en [CONVENTIONS.md](../CONVENTIONS.md) y [RULES.md](../RULES.md). |

Un documento de arquitectura usa `type: architecture` y [templates/architecture.md](../templates/architecture.md). No dupliques reglas de [AGENTS.md](../AGENTS.md) ni de [CONVENTIONS.md](../CONVENTIONS.md): enlázalas.
