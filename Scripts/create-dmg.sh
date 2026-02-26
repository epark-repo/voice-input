#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_NAME="VoiceInput"
APP_BUNDLE="$PROJECT_DIR/build/$APP_NAME.app"
DMG_DIR="$PROJECT_DIR/build/dmg"
DMG_OUTPUT="$PROJECT_DIR/build/$APP_NAME.dmg"
VERSION=$(defaults read "$APP_BUNDLE/Contents/Info.plist" CFBundleShortVersionString 2>/dev/null || echo "1.0.0")

if [ ! -d "$APP_BUNDLE" ]; then
    echo "Error: $APP_BUNDLE not found. Run 'make build' first."
    exit 1
fi

echo "==> Creating DMG for $APP_NAME v$VERSION..."

# Clean up
rm -rf "$DMG_DIR" "$DMG_OUTPUT"
mkdir -p "$DMG_DIR"

# Copy app to staging directory
cp -R "$APP_BUNDLE" "$DMG_DIR/"

# Create symlink to Applications
ln -s /Applications "$DMG_DIR/Applications"

# Create DMG
hdiutil create \
    -volname "$APP_NAME" \
    -srcfolder "$DMG_DIR" \
    -ov \
    -format UDZO \
    "$DMG_OUTPUT"

# Clean up staging
rm -rf "$DMG_DIR"

echo "==> DMG created: $DMG_OUTPUT"
echo "==> Size: $(du -h "$DMG_OUTPUT" | cut -f1)"
