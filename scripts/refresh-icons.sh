#!/usr/bin/env bash
# Drop the cached green Dock icon for this bundle.
set -euo pipefail
killall KeepAwake 2>/dev/null || true
rm -rf "${HOME}/Library/Caches/com.apple.iconservices.store" 2>/dev/null || true
killall Dock 2>/dev/null || true
echo "Icon cache cleared. In Xcode: Product → Clean Build Folder, then ⌘R."
echo "The running app sets a black-and-white Dock tile itself."
