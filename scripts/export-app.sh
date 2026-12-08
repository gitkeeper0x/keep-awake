#!/usr/bin/env bash
# Build a Release KeepAwake.app and pack dist/KeepAwake.dmg.
# Run this on a Mac with Xcode. The disk image is not notarized.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DIST="$ROOT/dist"
DERIVED="$DIST/DerivedData"
STAGE="$DIST/dmg-root"
APP_NAME="KeepAwake"
PROJECT="$ROOT/KeepAwake/KeepAwake.xcodeproj"

rm -rf "$STAGE"
mkdir -p "$DIST" "$STAGE"

# Scheme name KeepAwake also matches the Swift package, which only builds
# KeepAwakeCore. KeepAwakeApp exists only on the application project.
echo "export-app: scheme KeepAwakeApp"
(
  cd "$ROOT/KeepAwake"
  xcodebuild \
    -project "$PROJECT" \
    -scheme KeepAwakeApp \
    -configuration Release \
    -destination "platform=macOS" \
    -derivedDataPath "$DERIVED" \
    CODE_SIGNING_ALLOWED=NO \
    build
)

APP="$(find "$DERIVED" -type d -name "$APP_NAME.app" 2>/dev/null | head -1 || true)"
if [[ -z "${APP}" || ! -d "$APP" ]]; then
  echo "KeepAwake.app was not built. The log must mention scheme KeepAwakeApp, not Package.swift." >&2
  exit 1
fi
echo "Using $APP"

# Ad-hoc signature so the app can launch. Hardened runtime is on in the project.
codesign --force --deep --options runtime --sign - "$APP"

cp -R "$APP" "$STAGE/$APP_NAME.app"
ln -s /Applications "$STAGE/Applications"
cat > "$STAGE/Install.txt" <<'EOF'
Drag KeepAwake into Applications, then open it from there.

The first time, macOS may block an app that is not from the App Store.
Right-click KeepAwake in Applications and choose Open.

KeepAwake lives in the menu bar. Choose Show Icon if you want the Dock icon.
EOF

DMG="$DIST/$APP_NAME.dmg"
rm -f "$DMG"
hdiutil create \
  -volname "$APP_NAME" \
  -srcfolder "$STAGE" \
  -ov \
  -format UDZO \
  "$DMG"

ditto -c -k --keepParent "$STAGE/$APP_NAME.app" "$DIST/$APP_NAME.zip"

echo "Installable disk image: $DMG"
echo "Zip: $DIST/$APP_NAME.zip"
