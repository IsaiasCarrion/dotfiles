# runbooks/

Procedimientos operativos verificados. Elige el subdirectorio según el motivo de consulta; crea solo las categorías que tengan contenido real.

| Subdirectorio | Situación del lector |
| --- | --- |
| `deployment/` | Algo debe instalarse, configurarse o recuperarse por primera vez. |
| [maintenance/](maintenance/operar-sesiones-runtime.md) | Tarea recurrente o de mantenimiento: ejecución, revisión y cierre de sesiones de runtime. |
| `troubleshooting/` | Algo está roto y la causa es desconocida. |

Un runbook que nunca se ejecutó es un borrador, no un runbook. Los procedimientos indican contexto, requisitos previos, verificación y reversión; ver [CONVENTIONS.md](../CONVENTIONS.md).

La razón de cómo se diseñan las cosas vive en [decisions/](../decisions/README.md), el estado construido en [architecture/](../architecture/README.md). Un procedimiento que cambia el sistema debe mantener actualizado ese documento de arquitectura.
