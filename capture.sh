#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
CAPTURE_URL="${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL to capture.}"
CAPTURE_DIR="${CAPTURE_DIR:?Set CAPTURE_DIR to an evidence directory.}"
[[ "$CAPTURE_DIR" = /* ]] || { echo 'CAPTURE_DIR must be an absolute path.' >&2; exit 1; }
case "$CAPTURE_DIR/" in
  "$PROJECT_DIR/"*) echo 'Capture evidence must be kept outside the project source.' >&2; exit 1 ;;
esac
RUNTIME_DIR="${RUNTIME_DIR:-/home/runner/work/_temp/omgithub-runtime}"
CAPTURE_RUNNER="$RUNTIME_DIR/scripts/default-capture.mjs"
[[ -f "$CAPTURE_RUNNER" ]] || { echo "Capture runtime is unavailable: $CAPTURE_RUNNER" >&2; exit 1; }

/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
# The runtime launches and closes its own browser, navigates to CAPTURE_URL
# without rewriting it, waits on the rendered game canvas, and saves both views.
/usr/bin/time -p env \
  CAPTURE_URL="$CAPTURE_URL" \
  CAPTURE_DIR="$CAPTURE_DIR" \
  CAPTURE_STRICT=1 \
  CAPTURE_READY_SELECTOR="#game" \
  node "$CAPTURE_RUNNER"
