#!/bin/bash
# Compila y ejecuta la app embebida. Usa --dev para abrir con scapp.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SDK_BIN="$ROOT_DIR/sciter-js-sdk-main/bin/linux/x64"

if [[ "${1:-}" == "--dev" ]]; then
  shift
  export LD_LIBRARY_PATH="$SDK_BIN:${LD_LIBRARY_PATH:-}"
  exec "$SDK_BIN/scapp" "$ROOT_DIR/app/main.htm" "$@"
fi

"$ROOT_DIR/build.sh"

export LD_LIBRARY_PATH="$SDK_BIN:${LD_LIBRARY_PATH:-}"
exec "$ROOT_DIR/build/mi-app" "$@"
