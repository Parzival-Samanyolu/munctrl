#!/usr/bin/env bash
# Build MUNApp from the command line using only Xcode Command Line Tools.
# Usage: ./build.sh [debug|release]   (default: release)

set -euo pipefail

CONFIG="${1:-release}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

if ! command -v swift >/dev/null 2>&1; then
    echo "error: 'swift' not found. Install the Xcode Command Line Tools:"
    echo "       xcode-select --install"
    exit 1
fi

echo "==> Building MUNApp ($CONFIG) with swift build"
swift build -c "$CONFIG"

echo "==> Build complete."
BIN=".build/$CONFIG/MUNApp"
if [[ ! -x "$BIN" ]]; then
    echo "error: expected binary not found at $BIN"
    exit 1
fi

echo "==> Bundling into MUNApp.app"
"$ROOT_DIR/bundle_app.sh" "$BIN" "$ROOT_DIR/MUNApp.app"

echo ""
echo "Done. Launch the app with:"
echo "    open \"$ROOT_DIR/MUNApp.app\""
