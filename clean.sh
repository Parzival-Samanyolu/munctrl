#!/usr/bin/env bash
# Remove build artifacts and the bundled .app
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
rm -rf "$ROOT_DIR/.build" "$ROOT_DIR/MUNApp.app"
echo "Cleaned ./.build and ./MUNApp.app"
