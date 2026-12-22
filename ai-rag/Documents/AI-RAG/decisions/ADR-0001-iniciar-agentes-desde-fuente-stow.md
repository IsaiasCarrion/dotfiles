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
  - ../AGENTS.md
  - ../agents/opencode.md
  - ../agents/hermes.md
  - ../scripts/opencode-ai-rag.sh
  - ../scripts/hermes-ai-rag.sh
---

# ADR-0001: Iniciar agentes desde la fuente canónica de Stow

## Contexto

El espacio de trabajo se edita en `~/dotfiles/ai-rag/Documents/AI-RAG/` y se expone en `~/Documents/AI-RAG` mediante symlinks por archivo de GNU Stow con `--no-folding`. Las pruebas del 2026-12-22 verificaron que OpenCode `2.6.6` y Hermes `1.0.0` no cargan el `AGENTS.md` del espacio cuando se inician en el destino: OpenCode no incorpora el archivo enlazado fuera del directorio de trabajo y Hermes descarta archivos de contexto cuyo destino resuelva fuera del proyecto. Ambos sí lo cargan cuando el directorio de trabajo es la fuente canónica.

## Decisión

Iniciar OpenCode y Hermes desde la fuente canónica `~/dotfiles/ai-rag/Documents/AI-RAG/`, usando los wrappers `scripts/opencode-ai-rag.sh` y `scripts/hermes-ai-rag.sh`, que resuelven su propia ruta real, cambian a la fuente y ejecutan el agente con todos los argumentos. El destino `~/Documents/AI-RAG` sigue siendo la ruta de lectura y edición para humanos, pero no el directorio de inicio de los agentes.

## Consecuencias

- **Positivas:** las instrucciones compartidas se cargan realmente sin modificar configuraciones globales; los wrappers son reversibles y no añaden dependencias.
- **Negativas:** los agentes que se inician manualmente en `~/Documents/AI-RAG` no reciben el protocolo automáticamente y pueden trabajar sin leer las reglas; se documenta la limitación y el wrapper como camino recomendado.
- **Trade-offs aceptados:** se prefiere una solución local y explícita antes de tocar `~/.config/opencode/` o `~/.hermes/config.yaml`.

## Alternativas consideradas

| Alternativa | Motivo por el que no se eligió |
| --- | --- |
| Copiar `AGENTS.md` al destino como archivo regular | Rompe la gestión de Stow y duplica la fuente de verdad |
| Modificar la configuración global de OpenCode o instalar un plugin | Requiere autorización, mantenimiento y una dependencia adicional; no era necesaria para cargar instrucciones |
| Activar hooks globales de Hermes | Requiere editar `~/.hermes/config.yaml` con consentimiento y allowlist; fuera del alcance seguro de esta etapa |
| Usar `stow --adopt` o cambiar la estrategia de enlaces | Prohibido por las restricciones y rompería la fuente canónica |

## Estado

VERIFIED (aceptada e implementada con wrappers y documentación).

## Notas de cambios

- 2026-12-22 — Decisión registrada tras verificar la carga real en ambos agentes.

## Fuentes

- Pruebas del 2026-12-22 con OpenCode `2.6.6` y Hermes `1.0.0` en `~/Documents/AI-RAG` y en `~/dotfiles/ai-rag/Documents/AI-RAG/`.
- [agents/opencode.md](../agents/opencode.md), [agents/hermes.md](../agents/hermes.md) y [scripts/README.md](../scripts/README.md).
