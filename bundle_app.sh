#!/usr/bin/env bash
# Package a compiled MUNApp binary into a real macOS .app bundle.
# Usage: ./bundle_app.sh <path-to-MUNApp-binary> <output-path/MUNApp.app>

set -euo pipefail

if [[ $# -lt 2 ]]; then
    echo "usage: $0 <binary> <output.app>"
    exit 1
fi

BIN_PATH="$1"
APP_PATH="$2"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ ! -f "$BIN_PATH" ]]; then
    echo "error: binary not found: $BIN_PATH"
    exit 1
fi

# Generate the app icon (idempotent — only rebuilds if missing or stale)
ICON_PATH="$ROOT_DIR/Resources/AppIcon.icns"
ICON_SCRIPT="$ROOT_DIR/Tools/make_icon.swift"
if [[ ! -f "$ICON_PATH" || "$ICON_SCRIPT" -nt "$ICON_PATH" ]]; then
    echo "==> Generating AppIcon.icns"
    ( cd "$ROOT_DIR" && swift "$ICON_SCRIPT" )
fi

# Wipe any previous bundle
rm -rf "$APP_PATH"
mkdir -p "$APP_PATH/Contents/MacOS"
mkdir -p "$APP_PATH/Contents/Resources"

cp "$BIN_PATH" "$APP_PATH/Contents/MacOS/MUNApp"
chmod +x "$APP_PATH/Contents/MacOS/MUNApp"

# Copy Info.plist
cp "$ROOT_DIR/Info.plist" "$APP_PATH/Contents/Info.plist"

# Copy icon
if [[ -f "$ICON_PATH" ]]; then
    cp "$ICON_PATH" "$APP_PATH/Contents/Resources/AppIcon.icns"
fi

# Write the PkgInfo file (required for some Launch Services pathways)
printf 'APPL????' > "$APP_PATH/Contents/PkgInfo"

# Ad-hoc sign so Gatekeeper can launch it locally
if command -v codesign >/dev/null 2>&1; then
    codesign --force --sign - "$APP_PATH" >/dev/null 2>&1 || true
fi

echo "==> Built $APP_PATH"
