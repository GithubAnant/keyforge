#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG="${1:-release}"
APP="$ROOT/dist/Keyforge.app"
CONTENTS="$APP/Contents"
MACOS="$CONTENTS/MacOS"
RESOURCES="$CONTENTS/Resources"

swift build -c "$CONFIG"

mkdir -p "$MACOS" "$RESOURCES"
cp "$ROOT/.build/$CONFIG/Keyforge" "$MACOS/Keyforge"
cp "$ROOT/Packaging/Info.plist" "$CONTENTS/Info.plist"
cp "$ROOT/Packaging/PkgInfo" "$CONTENTS/PkgInfo"
chmod +x "$MACOS/Keyforge"

if command -v codesign >/dev/null 2>&1; then
  codesign --force --sign - "$APP" >/dev/null 2>&1 || true
fi

echo "$APP"
