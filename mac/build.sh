#!/bin/bash
# Compila Typewriter.app.  Uso:  ./mac/build.sh  [--install | --dmg]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/build/Typewriter.app"
TMP="$ROOT/build/tmp"

rm -rf "$OUT" "$TMP"
mkdir -p "$OUT/Contents/MacOS" "$OUT/Contents/Resources" "$TMP"

# 1. ejecutable
# universal: Apple Silicon + Intel, desde macOS 12
for arch in arm64 x86_64; do
  xcrun swiftc -O -target "$arch-apple-macos12.0" -o "$TMP/Typewriter-$arch" \
    "$ROOT/mac/main.swift" "$ROOT/mac/Haptics.swift" \
    -framework Cocoa -framework WebKit -framework UniformTypeIdentifiers
done
lipo -create "$TMP/Typewriter-arm64" "$TMP/Typewriter-x86_64" -output "$OUT/Contents/MacOS/Typewriter"

# 2. ícono
xcrun swiftc -o "$TMP/icon" "$ROOT/mac/icon.swift" -framework Cocoa
"$TMP/icon" "$TMP/icon1024.png"
ICONSET="$TMP/AppIcon.iconset"; mkdir -p "$ICONSET"
for s in 16 32 128 256 512; do
  sips -z $s $s "$TMP/icon1024.png" --out "$ICONSET/icon_${s}x${s}.png" >/dev/null
  sips -z $((s*2)) $((s*2)) "$TMP/icon1024.png" --out "$ICONSET/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$OUT/Contents/Resources/AppIcon.icns"

# 3. página y recursos
cp "$ROOT/mac/Info.plist" "$OUT/Contents/Info.plist"
cp -R "$ROOT/web" "$OUT/Contents/Resources/web"

# 4. firma local (ad-hoc)
codesign --force --deep -s - "$OUT" >/dev/null
rm -rf "$TMP"
echo "✓ $OUT"

if [[ "${1:-}" == "--install" ]]; then
  osascript -e 'tell application "Typewriter" to quit' >/dev/null 2>&1 || true
  rm -rf "/Applications/Typewriter.app"
  cp -R "$OUT" "/Applications/Typewriter.app"
  echo "✓ instalada en /Applications/Typewriter.app"
fi

if [[ "${1:-}" == "--dmg" ]]; then
  STAGE="$ROOT/build/dmg"; DMG="$ROOT/build/Typewriter-Mac.dmg"
  rm -rf "$STAGE" "$DMG"; mkdir -p "$STAGE"
  cp -R "$OUT" "$STAGE/"; ln -s /Applications "$STAGE/Applications"
  hdiutil create -quiet -volname Typewriter -srcfolder "$STAGE" -format UDZO "$DMG"
  rm -rf "$STAGE"
  echo "✓ $DMG"
fi
