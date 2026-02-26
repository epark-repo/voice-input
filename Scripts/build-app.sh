#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_CONFIG="${1:-release}"
BUILD_DIR="$PROJECT_DIR/.build/$BUILD_CONFIG"
APP_NAME="VoiceInput"
APP_BUNDLE="$PROJECT_DIR/build/$APP_NAME.app"
CONTENTS_DIR="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

echo "==> Building $APP_NAME ($BUILD_CONFIG)..."
cd "$PROJECT_DIR"
swift build -c "$BUILD_CONFIG"

echo "==> Assembling .app bundle..."
rm -rf "$APP_BUNDLE"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"

cp "$BUILD_DIR/$APP_NAME" "$MACOS_DIR/$APP_NAME"
cp "$PROJECT_DIR/Sources/VoiceInput/Resources/Info.plist" "$CONTENTS_DIR/Info.plist"

ENTITLEMENTS="$PROJECT_DIR/Sources/VoiceInput/Resources/VoiceInput.entitlements"

echo "==> Code signing..."
codesign --force --sign - \
    --entitlements "$ENTITLEMENTS" \
    --deep \
    "$APP_BUNDLE"

echo "==> Done: $APP_BUNDLE"
