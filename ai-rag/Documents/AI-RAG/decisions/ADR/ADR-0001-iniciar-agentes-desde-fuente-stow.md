---
id: adr-0001-iniciar-agentes-desde-fuente-stow
title: "ADR-0001: Iniciar agentes desde la fuente canónica de Stow"
type: decision
status: VERIFIED
created: 2026-12-22
updated: 2026-12-22
project: ai-rag
tags:
  - adr
  - stow
  - agentes
tools:
  - opencode
  - hermes
  - terminal
confidence: high
related:
  - ../../AGENTS.md
  - ../../agents/opencode.md
  - ../../agents/hermes.md
  - ../../scripts/opencode-ai-rag.sh
  - ../../scripts/hermes-ai-rag.sh
  - ADR-0002-estructura-portable-ai-rag.md
---

# ADR-0001: Iniciar agentes desde la fuente canónica de Stow

## Contexto

El espacio de trabajo se edita en `~/dotfiles/ai-rag/Documents/AI-RAG/` y se expone en `~/Documents/AI-RAG` mediante symlinks por archivo de GNU Stow con `--no-folding`. Las pruebas del 2026-12-22 verificaron que OpenCode `2.6.6` y Hermes `1.0.0` no cargan el `AGENTS.md` del espacio cuando se inician en el destino: OpenCode no incorpora el archivo enlazado fuera del directorio de trabajo y Hermes descarta archivos de contexto cuyo destino resuelva fuera del proyecto. Ambos sí lo cargan cuando el directorio de trabajo es la fuente canónica.

## Problema

Iniciar los agentes en el destino de Stow impedía que recibieran automáticamente el protocolo compartido, sin que se quisiera modificar configuraciones personales ni duplicar `AGENTS.md`.

## Alternativas consideradas

| Alternativa | Motivo por el que no se eligió |
| --- | --- |
| Copiar `AGENTS.md` al destino como archivo regular | Rompe la gestión de Stow y duplica la fuente de verdad |
| Modificar la configuración global de OpenCode o instalar un plugin | Requiere autorización, mantenimiento y una dependencia adicional; no era necesaria para cargar instrucciones |
| Activar hooks globales de Hermes | Requiere editar `~/.hermes/config.yaml` con consentimiento y allowlist; fuera del alcance seguro de esta etapa |
| Usar `stow --adopt` o cambiar la estrategia de enlaces | Prohibido por las restricciones y rompería la fuente canónica |

## Decisión

Iniciar OpenCode y Hermes desde la fuente canónica `~/dotfiles/ai-rag/Documents/AI-RAG/`, usando los wrappers `scripts/opencode-ai-rag.sh` y `scripts/hermes-ai-rag.sh`, que resuelven su propia ruta real, cambian a la fuente y ejecutan el agente con todos los argumentos. El destino `~/Documents/AI-RAG` sigue siendo la ruta de lectura y edición para humanos, pero no el directorio de inicio de los agentes.

## Justificación

Los wrappers son locales, reversibles, sin dependencias nuevas y permiten que ambos agentes carguen las instrucciones compartidas sin tocar configuración personal. Las pruebas verificadas el 2026-12-22 mostraron la diferencia entre iniciar en destino y en fuente.

## Consecuencias

- **Positivas:** las instrucciones compartidas se cargan realmente sin modificar configuraciones globales; los wrappers son reversibles y no añaden dependencias.
- **Negativas:** los agentes que se inician manualmente en `~/Documents/AI-RAG` no reciben el protocolo automáticamente y pueden trabajar sin leer las reglas; se documenta la limitación y el wrapper como camino recomendado.
- **Trade-offs aceptados:** se prefiere una solución local y explícita antes de tocar `~/.config/opencode/` o `~/.hermes/config.yaml`.

## Corrección de contexto (2026-12-22)

La verificación independiente del 2026-12-22 no reprodujo la afirmación de que OpenCode `2.6.6` ignora `AGENTS.md` en el destino: con `opencode run --archived --format json` y un prompt que prohibía usar herramientas, OpenCode en `~/Documents/AI-RAG` devolvió contenido exclusivo de `AGENTS.md` de AI-RAG; una ejecución de control en `/tmp` no recibió ese contexto. Hermes sí mantuvo la limitación: `hermes prompt-size --json` midió 557 caracteres de contexto en destino frente a 13 248 en la fuente. La decisión de iniciar ambos desde la fuente o mediante wrappers se mantiene por integración uniforme, requisito de Hermes y captura de runtime, no porque OpenCode carezca de contexto en destino. No se reescribe el contexto histórico.

## Estado

VERIFIED (aceptada e implementada con wrappers y documentación; sigue vigente tras ADR-0002, con la corrección de contexto del 2026-12-22).

## Notas de cambios

- 2026-12-22 — Decisión registrada tras verificar la carga real en ambos agentes.
- 2026-12-22 — Enlaces actualizados a la jerarquía portable y referencia a ADR-0002; la decisión no cambia.
- 2026-12-22 — Corrección de contexto añadida: la prueba independiente sí observó carga de `AGENTS.md` en OpenCode iniciado en el destino; la decisión se mantiene por Hermes y uniformidad de runtime.

## Fuentes

- Pruebas del 2026-12-22 con OpenCode `2.6.6` y Hermes `1.0.0` en `~/Documents/AI-RAG` y en `~/dotfiles/ai-rag/Documents/AI-RAG/`.
- [agents/opencode.md](../../agents/opencode.md), [agents/hermes.md](../../agents/hermes.md) y [scripts/README.md](../../scripts/README.md).
