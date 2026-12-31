#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

RES_DIR="$ROOT_DIR/Sources/NewIconCore/Resources/BuiltinIcons"
TMP_ICON="$ROOT_DIR/.build/AppIcon.png"
TMP_ICONSET="$ROOT_DIR/.build/AppIcon.iconset"
APP_BUNDLE="$ROOT_DIR/dist/NewIcon.app"

mkdir -p "$RES_DIR" "$ROOT_DIR/.build"

if [ ! -f "$RES_DIR/unified-fallback.png" ]; then
    touch "$RES_DIR/.placeholder"
fi

swift build -c release --product new-icon-cli
"$ROOT_DIR/.build/release/new-icon-cli" export-builtin-icons "$RES_DIR" --app-icon "$TMP_ICON"
rm -f "$RES_DIR/.placeholder"

rm -rf "$TMP_ICONSET"
mkdir -p "$TMP_ICONSET"
sips -z 16 16 "$TMP_ICON" --out "$TMP_ICONSET/icon_16x16.png" >/dev/null
sips -z 32 32 "$TMP_ICON" --out "$TMP_ICONSET/icon_16x16@2x.png" >/dev/null
sips -z 32 32 "$TMP_ICON" --out "$TMP_ICONSET/icon_32x32.png" >/dev/null
sips -z 64 64 "$TMP_ICON" --out "$TMP_ICONSET/icon_32x32@2x.png" >/dev/null
sips -z 128 128 "$TMP_ICON" --out "$TMP_ICONSET/icon_128x128.png" >/dev/null
sips -z 256 256 "$TMP_ICON" --out "$TMP_ICONSET/icon_128x128@2x.png" >/dev/null
sips -z 256 256 "$TMP_ICON" --out "$TMP_ICONSET/icon_256x256.png" >/dev/null
sips -z 512 512 "$TMP_ICON" --out "$TMP_ICONSET/icon_256x256@2x.png" >/dev/null
sips -z 512 512 "$TMP_ICON" --out "$TMP_ICONSET/icon_512x512.png" >/dev/null
cp "$TMP_ICON" "$TMP_ICONSET/icon_512x512@2x.png"

swift build -c release

rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS" "$APP_BUNDLE/Contents/Resources/BuiltinIcons"

cp "$ROOT_DIR/.build/release/NewIconApp" "$APP_BUNDLE/Contents/MacOS/NewIconApp"
cp "$ROOT_DIR/.build/release/new-icon-cli" "$APP_BUNDLE/Contents/MacOS/new-icon-cli"
cp "$ROOT_DIR/.build/release/new-icon-daemon" "$APP_BUNDLE/Contents/MacOS/new-icon-daemon"
chmod +x "$APP_BUNDLE/Contents/MacOS/NewIconApp" "$APP_BUNDLE/Contents/MacOS/new-icon-cli" "$APP_BUNDLE/Contents/MacOS/new-icon-daemon"

cp -R "$ROOT_DIR/.build/release/NewIcon_NewIconCore.bundle" "$APP_BUNDLE/Contents/Resources/"
cp "$RES_DIR/"*.png "$APP_BUNDLE/Contents/Resources/BuiltinIcons/"
iconutil -c icns "$TMP_ICONSET" -o "$APP_BUNDLE/Contents/Resources/AppIcon.icns"

cat > "$APP_BUNDLE/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>zh_CN</string>
    <key>CFBundleDisplayName</key>
    <string>NewIcon</string>
    <key>CFBundleExecutable</key>
    <string>NewIconApp</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>local.newicon.app</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>NewIcon</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
PLIST

codesign --force --deep --sign - "$APP_BUNDLE"
echo "BUNDLED: $APP_BUNDLE"
