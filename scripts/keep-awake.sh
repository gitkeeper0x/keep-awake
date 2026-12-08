#!/usr/bin/env bash
# Quick CLI fallback: keep the Mac awake without blocking display sleep.
# Equivalent assertion to the KeepAwake menu bar app (caffeinate -i).
set -euo pipefail

DURATION="${1:-}"

usage() {
  cat <<'EOF'
Usage: ./scripts/keep-awake.sh [seconds]

Keeps the system from idle-sleeping. The display may still sleep and the
screen may lock. Press Ctrl+C to stop.

Examples:
  ./scripts/keep-awake.sh          # until interrupted
  ./scripts/keep-awake.sh 3600     # for one hour
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "This script only works on macOS." >&2
  exit 1
fi

if [[ -n "$DURATION" ]]; then
  if ! [[ "$DURATION" =~ ^[0-9]+$ ]]; then
    echo "Duration must be a number of seconds." >&2
    usage >&2
    exit 1
  fi
  echo "KeepAwake: preventing idle sleep for ${DURATION}s (display may sleep)."
  exec caffeinate -i -t "$DURATION"
fi

echo "KeepAwake: preventing idle sleep until you press Ctrl+C (display may sleep)."
exec caffeinate -i
