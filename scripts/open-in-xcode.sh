#!/usr/bin/env bash
# Opens the runnable macOS app project (not Package.swift).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
open "$ROOT/KeepAwake/KeepAwake.xcodeproj"
