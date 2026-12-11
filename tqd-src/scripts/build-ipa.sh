#!/usr/bin/env bash
# Build TQD.ipa on a Mac (Xcode 16+). Unsigned IPA -> ready for enterprise signing / sideload tools.
# Usage: ./scripts/build-ipa.sh [Release|Debug]
set -euo pipefail

CONFIG="${1:-Release}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

command -v xcodebuild >/dev/null || { echo "xcodebuild not found — cần macOS + Xcode 16+"; exit 1; }

echo "==> Build $CONFIG (unsigned)"
xcodebuild \
  -project ThreeOneOSFive.xcodeproj \
  -target 3105 \
  -configuration "$CONFIG" \
  -sdk iphoneos \
  SYMROOT="$PWD/build" \
  OBJROOT="$PWD/build/obj" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGN_ENTITLEMENTS="" \
  build

APP="$(find build -maxdepth 3 -type d -name '*.app' | head -n 1)"
[ -n "$APP" ] || { echo "Không tìm thấy .app"; exit 1; }

echo "==> Package IPA"
rm -rf Payload TQD-unsigned.ipa
mkdir -p Payload
cp -R "$APP" Payload/
zip -qry TQD-unsigned.ipa Payload

echo "==> Done: $ROOT/TQD-unsigned.ipa"
ls -lh TQD-unsigned.ipa
shasum -a 256 TQD-unsigned.ipa
