#!/usr/bin/env bash
# bootstrap.sh — restauración en un comando para este entorno Arch Linux.
# El trabajo real vive en scripts/; este envoltorio solo mantiene el punto de entrada.

set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
exec "$ROOT/scripts/bootstrap.sh" "$@"
