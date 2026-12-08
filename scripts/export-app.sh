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

PRODUCTS="$DIST/Products"
rm -rf "$STAGE" "$PRODUCTS"
mkdir -p "$DIST" "$STAGE" "$PRODUCTS"

# -scheme KeepAwake can select the Swift package and build only KeepAwakeCore.
# -target builds the macOS app. Run beside the xcodeproj so Package.swift
# is not the implicit project.
(
  cd "$ROOT/KeepAwake"
  xcodebuild \
    -project "$PROJECT" \
    -target "$APP_NAME" \
    -configuration Release \
    -destination "platform=macOS" \
    -derivedDataPath "$DERIVED" \
    CODE_SIGN_STYLE=Manual \
    "CODE_SIGN_IDENTITY=-" \
    CODE_SIGNING_REQUIRED=NO \
    DEVELOPMENT_TEAM= \
    build
)

APP="$(find "$DERIVED/Build/Products" "$PRODUCTS" -type d -name "$APP_NAME.app" 2>/dev/null | head -1 || true)"
if [[ -z "${APP}" || ! -d "$APP" ]]; then
  echo "Build succeeded but KeepAwake.app was not found under $PRODUCTS or $DERIVED/Build/Products" >&2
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
