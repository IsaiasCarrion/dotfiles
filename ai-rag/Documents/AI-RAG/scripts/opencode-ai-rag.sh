#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
SOURCE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PROJECT="${AI_RAG_PROJECT:-ai-rag}"
STATE_DIR="${AI_RAG_STATE_DIR:-$HOME/.local/state/ai-rag}"
TRACKER="$SOURCE_DIR/scripts/session-track.py"

export AI_RAG_PROJECT="$PROJECT"
export AI_RAG_STATE_DIR="$STATE_DIR"
export AI_RAG_WORKSPACE="$SOURCE_DIR"

# Escribe el contexto que lee el plugin local de OpenCode (el servidor persistente
# de OpenCode no hereda variables de entorno de cada invocación del wrapper).
python3 "$TRACKER" context \
  --workspace "$SOURCE_DIR" --project "$PROJECT" --state-dir "$STATE_DIR" >/dev/null 2>&1 || true

mkdir -p "$STATE_DIR/markers"
MARKER="$STATE_DIR/markers/opencode-$$-$RANDOM.marker"
: > "$MARKER"

cd "$SOURCE_DIR"
set +e
opencode "$@"
RC=$?
set -e

# Complementa la captura del plugin (por ejemplo, redirecciones de shell dentro
# del espacio de trabajo) y se apoya en el estado de runtime ya existente.
python3 "$TRACKER" record-files --root "$SOURCE_DIR" --agent opencode \
  --since-marker "$MARKER" --state-dir "$STATE_DIR" >/dev/null 2>&1 || true
rm -f "$MARKER"
exit "$RC"
