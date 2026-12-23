# agents/

Guías de integración específicas por agente. Las convenciones compartidas y el conocimiento permanecen en los documentos raíz y en los directorios temáticos; estos archivos solo explican cómo un agente específico los usa.

| Agente | Guía |
| --- | --- |
| OpenCode | [opencode.md](opencode.md) |
| Hermes | [hermes.md](hermes.md) |

Ambos agentes cargan el [AGENTS.md](../AGENTS.md) compartido cuando se inician en la raíz del espacio de trabajo o mediante los wrappers de [scripts/](../scripts/README.md). Los formatos de configuración y los mecanismos propios de cada aplicación permanecen fuera del paquete y no se modifican desde AI-RAG.
