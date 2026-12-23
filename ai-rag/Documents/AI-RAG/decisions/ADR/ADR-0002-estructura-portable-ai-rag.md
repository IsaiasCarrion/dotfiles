---
id: adr-0002-estructura-portable-ai-rag
title: "ADR-0002: Estructura portable y runtime independiente de agentes"
type: decision
status: VERIFIED
created: 2026-12-22
updated: 2026-12-22
project: ai-rag
tags:
  - adr
  - portabilidad
  - arquitectura
  - runtime
tools:
  - terminal
confidence: high
related:
  - ../../INDEX.md
  - ../../AGENTS.md
  - ../../RULES.md
  - ../../CONVENTIONS.md
  - ADR-0001-iniciar-agentes-desde-fuente-stow.md
  - ../../architecture/system/workspace.md
  - ../../architecture/workflows/documentation.md
  - ../../projects/development/ai-rag/overview.md
  - ../../knowledge/technical/ai-rag-runtime.md
---

# ADR-0002: Estructura portable y runtime independiente de agentes

## Contexto y problema

La versión anterior de AI-RAG había acumulado un directorio de sesiones permanentes, borradores, una cola de revisión con archivo de aprobados, varios README de andamiaje, investigación plana y configuración local de OpenCode dentro del paquete. Eso duplicaba conocimiento, hacía que la documentación dependiera de agentes concretos y convertía cada ejecución en una nota histórica que competía con las fuentes definitivas.

Se necesita una base Markdown KISS, portable entre máquinas y agentes, con una sola fuente de verdad por conocimiento y con automatización limitada a lo verificable.

## Alternativas consideradas

| Alternativa | Motivo por el que no se eligió |
| --- | --- |
| Mantener sesiones y borradores como archivo histórico | Duplica el relato del trabajo, crece sin límite y obliga a revisar documentos no reutilizables. |
| Conservar el plugin local de OpenCode dentro del paquete | Ata la estructura a un agente y a su versión; el requisito es un paquete independiente de OpenCode y Hermes. |
| Mover el plugin a configuración personal y modificar hooks globales | Requiere autorización explícita y mantenimiento externo; no es necesario para la memoria Markdown. |
| Crear todos los subdirectorios con README vacíos | Genera andamiaje sin contenido y contradice la regla de no inventar documentación. |
| Usar una base de datos o índice vectorial | Aporta complejidad y dependencias innecesarias; la búsqueda determinista con `rg` es suficiente. |
| Mantener handoffs completados en un archivo | Conserva transferencias obsoletas como segunda documentación; la información importante debe promoverse primero. |

## Decisión

Adoptar la jerarquía portable aprobada:

- `agents/`, `architecture/{system,workflows,standards}`, `decisions/ADR/`, `handoff/pending/`, `knowledge/{concepts,references,technical}`, `projects/{career,development,homelab}`, `research/{active,archive}`, `runbooks/{deployment,maintenance,troubleshooting}`, `scripts/` y `templates/`.
- Crear solo directorios y archivos con contenido o navegación reales; los subdirectorios opcionales se crean cuando aportan valor.
- Eliminar el directorio permanente de sesiones Markdown, los borradores, la cola de aprobación, los handoffs completados y los README de andamiaje.
- Mantener el estado de runtime fuera del repositorio, en `~/.local/state/ai-rag/`, con estados `ACTIVE`, `COMPLETED`, `INTERRUPTED` y `NEEDS_REVIEW`.
- Conservar `scripts/session-track.py` para iniciar, consultar, finalizar, vincular y recuperar runtime; nunca crear una nota permanente de sesión por ejecución. `finalize --doc`/`set-doc` vinculan documentos definitivos existentes y `--create-handoff` escribe solo en `handoff/pending/`.
- Retirar el plugin local de OpenCode sin copiarlo ni modificar configuración personal. Ambos wrappers usan captura por sesión e instantánea de archivos y cierre por salida o señal.
- Rediseñar `research/` como directorios por investigación con archivos opcionales `README.md`, `sources.md`, `hypotheses.md`, `experiments/`, `evidence/`, `analysis.md` y `conclusion.md`; al completarse puede pasar a `research/archive/` y sus conclusiones se promueven a documentos definitivos.
- Definir `knowledge/references/` como material permanente de consulta (tablas, especificaciones, matrices, glosarios, resúmenes), no como bibliografía ni almacén de enlaces externos.
- Separar `architecture/` en sistema, flujos y estándares sin duplicar la gobernanza canónica.

## Justificación

La estructura resultante tiene una sola fuente de verdad, enlaces relativos portables y automatización mínima. El runtime conserva la trazabilidad operativa sin mezclarse con el conocimiento ni depender de OpenCode o Hermes. La retirada del plugin cumple el requisito de portabilidad; su coste es una captura menos detallada, que se documenta como limitación en lugar de ocultarse.

## Consecuencias

- **Positivas:** paquete independiente de agentes, menos duplicación, navegación más clara, validación más estricta de enlaces, huérfanos y rutas eliminadas, y runtime reutilizable con cualquier agente que use los wrappers.
- **Negativas:** OpenCode deja de capturar comandos y herramientas individuales; ambos agentes solo registran sesión, objetivo cuando existe y archivos modificados por instantánea. Los cambios deben documentarse manualmente en el destino definitivo.
- **Trade-offs aceptados:** se prioriza simplicidad y portabilidad sobre una captura detallada; se elimina el historial de sesiones Markdown después de respaldarlo y promover el conocimiento útil.

## Estado

VERIFIED (aceptada e implementada el 2026-12-22; complementa ADR-0001 sin reemplazarlo).

## Notas de cambios

- 2026-12-22 — Decisión registrada e implementada con respaldo previo en `~/backups/ai-rag-redesign-20261222-233131/`.

## Fuentes

- Requisito de rediseño y confirmación de retirada directa del plugin de OpenCode, 2026-12-22.
- Inspección de la fuente canónica, Stow y scripts realizada el 2026-12-22.
- [Arquitectura del espacio de trabajo](../../architecture/system/workspace.md), [flujo documental](../../architecture/workflows/documentation.md) y [runtime](../../knowledge/technical/ai-rag-runtime.md), 2026-12-22.
