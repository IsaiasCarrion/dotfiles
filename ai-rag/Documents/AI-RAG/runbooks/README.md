# runbooks/

Procedimientos operativos. Elige el subdirectorio según el motivo por el que está aquí el lector.

| Subdirectorio | Situación del lector |
| --- | --- |
| [deployment/](deployment/README.md) | Algo debe instalarse, configurarse o recuperarse por primera vez. |
| [maintenance/](maintenance/README.md) | Vence una tarea recurrente: actualizaciones, copias, rotación, chequeos. |
| [troubleshooting/](troubleshooting/README.md) | Algo está roto y la causa es desconocida. |

Un runbook que nunca se ejecutó es un borrador, no un runbook. Los procedimientos deben indicar contexto, requisitos previos, verificación y reversión; ver [CONVENTIONS.md](../CONVENTIONS.md).

La razón de cómo se diseñan las cosas vive en [decisions/](../decisions/README.md), el estado construido resultante en [architecture/](../architecture/README.md). Un procedimiento que cambia el sistema debe mantener actualizado ese documento de arquitectura.
