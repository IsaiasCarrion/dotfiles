# decisions/

Decisiones arquitectónicas y técnicas importantes. Cada ADR vive en `ADR/` con nombre `ADR-NNNN-titulo-corto.md`, ID `adr-NNNN-titulo-corto` y plantilla [templates/decision.md](../templates/decision.md).

Un ADR registra contexto, problema, alternativas consideradas, decisión, justificación y consecuencias. Las decisiones aceptadas no se reescriben en silencio: un ADR posterior que las supersede las referencia y actualiza su estado.

## Decisiones registradas

- [ADR-0001: Iniciar agentes desde la fuente canónica de Stow](ADR/ADR-0001-iniciar-agentes-desde-fuente-stow.md) — VERIFIED; inicio de OpenCode y Hermes desde la fuente canónica.
- [ADR-0002: Estructura portable y runtime independiente de agentes](ADR/ADR-0002-estructura-portable-ai-rag.md) — VERIFIED; jerarquía actual, sin sesiones permanentes ni configuración específica de agentes en el paquete.

El razonamiento histórico permanece aquí; el estado construido vive en [architecture/](../architecture/README.md) y los procedimientos en [runbooks/](../runbooks/README.md).
