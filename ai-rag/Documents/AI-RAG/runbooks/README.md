# runbooks/

Operational procedures. Choose the subdirectory by the reason the reader is here.

| Subdirectory | Reader's situation |
| --- | --- |
| [deployment/](deployment/README.md) | Something must be installed, configured or recovered for the first time. |
| [maintenance/](maintenance/README.md) | A recurring task is due: updates, backups, rotation, checks. |
| [troubleshooting/](troubleshooting/README.md) | Something is broken and the cause is unknown. |

A runbook that has never been executed is a draft, not a runbook. Procedures must state context, prerequisites, verification and rollback; see [CONVENTIONS.md](../CONVENTIONS.md) §8.

Rationale for how things are designed lives in [decisions/](../decisions/README.md), the resulting as-built state in [architecture/](../architecture/README.md). A procedure that changes the system must keep that architecture document current.
