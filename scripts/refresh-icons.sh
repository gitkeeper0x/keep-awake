#!/usr/bin/env bash
# Drop the cached green Dock icon for this bundle.
set -euo pipefail
killall KeepAwake 2>/dev/null || true
rm -rf "${HOME}/Library/Caches/com.apple.iconservices.store" 2>/dev/null || true
killall Dock 2>/dev/null || true
echo "Icon cache cleared. Quit the old KeepAwake, then in Xcode: Product → Clean Build Folder, then ⌘R."
echo "The app bundle id is now com.keepawake.mac, and it paints a black Dock tile on launch."
