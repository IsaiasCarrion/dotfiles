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

cd "$SOURCE_DIR"

# Los comandos de inspección del binario no crean una sesión de runtime.
SKIP_TRACK=0
case "${1:-}" in
  --version|-v|--help|-h|models|auth|mcp|debug|stats|export|import|serve|upgrade|uninstall|plugin)
    SKIP_TRACK=1
    ;;
esac
if [ "$SKIP_TRACK" -eq 1 ]; then
  exec opencode "$@"
fi

OBJECTIVE="${AI_RAG_OBJECTIVE:-}"
START_ARGS=(start --root "$SOURCE_DIR" --workspace "$SOURCE_DIR" --agent opencode --project "$PROJECT" --state-dir "$STATE_DIR")
if [ -n "$OBJECTIVE" ]; then
  START_ARGS+=(--objective "$OBJECTIVE")
fi
RUNTIME="$(python3 "$TRACKER" "${START_ARGS[@]}")"
export AI_RAG_RUNTIME_ID="$RUNTIME"

mkdir -p "$STATE_DIR/markers"
MARKER="$STATE_DIR/markers/$RUNTIME.marker"
: > "$MARKER"

set +e
opencode "$@"
RC=$?
set -e

python3 "$TRACKER" record-files --root "$SOURCE_DIR" --runtime "$RUNTIME" \
  --since-marker "$MARKER" --state-dir "$STATE_DIR" >/dev/null 2>&1 || true
rm -f "$MARKER"

if [ "$RC" -eq 0 ]; then
  python3 "$TRACKER" complete --runtime "$RUNTIME" --exit-code 0 --state-dir "$STATE_DIR" >/dev/null 2>&1 || true
elif [ "$RC" -ge 128 ]; then
  SIGNAL=$((RC - 128))
  python3 "$TRACKER" interrupt --runtime "$RUNTIME" --exit-code "$RC" \
    --reason "proceso OpenCode terminado por señal $SIGNAL" --state-dir "$STATE_DIR" >/dev/null 2>&1 || true
else
  python3 "$TRACKER" needs-review --runtime "$RUNTIME" --exit-code "$RC" \
    --reason "OpenCode finalizó con código $RC" --state-dir "$STATE_DIR" >/dev/null 2>&1 || true
fi
exit "$RC"
