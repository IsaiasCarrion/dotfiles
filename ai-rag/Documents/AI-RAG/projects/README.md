# projects/

Seguimiento de proyectos, dividido por tipo de trabajo. Los proyectos aportan intención, alcance y contexto; el conocimiento genérico se enlaza desde [knowledge/](../knowledge/README.md) en lugar de repetirse.

Áreas disponibles:

| Subdirectorio | Alcance |
| --- | --- |
| `career/` | Objetivos, habilidades, certificaciones y registro de aprendizaje. |
| `development/` | Proyectos de código, scripts y herramientas. |
| `homelab/` | Iniciativas de infraestructura: alcance, fases y estado actual. |

## Estructura flexible de un proyecto

Cada proyecto real vive en `projects/<categoría>/<proyecto>/` y usa solo los archivos que aporten valor: `README.md`, `overview.md`, `objectives.md`, `architecture.md`, `components/`, `implementation/`, `operations/`, `issues/` y `references.md`. No crees documentos de relleno para completar la estructura.

## Proyectos registrados

- [AI-RAG](development/ai-rag/overview.md) — memoria técnica portable y runtime independiente de agentes.

El estado construido resultante pertenece a [architecture/](../architecture/README.md), los procedimientos a [runbooks/](../runbooks/README.md) y el razonamiento a [decisions/ADR/](../decisions/ADR/). Un proyecto terminado puede marcarse `OBSOLETE` cuando su conocimiento ya fue promovido; no se conserva como segunda descripción del sistema.
