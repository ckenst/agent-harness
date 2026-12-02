#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
# A python3 on PATH may be a stub that cannot run, such as the Windows Store
# alias, so use it only when it actually starts.
if command -v python3 >/dev/null 2>&1 && python3 -c "" >/dev/null 2>&1; then
  exec python3 "$SCRIPT_DIR/harness.py" "$@"
fi
exec python "$SCRIPT_DIR/harness.py" "$@"
