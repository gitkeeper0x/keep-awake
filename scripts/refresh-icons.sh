#!/usr/bin/env bash
# Clear stale Dock / icon caches after rebuilding KeepAwake.
set -euo pipefail
killall KeepAwake 2>/dev/null || true
killall Dock 2>/dev/null || true
# Icon Services cache (safe; regenerates automatically)
rm -rf "${HOME}/Library/Caches/com.apple.iconservices.store" 2>/dev/null || true
echo "Caches cleared. In Xcode: Product → Clean Build Folder, then ⌘R."
