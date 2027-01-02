#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

bash "$ROOT_DIR/scripts/bundle-app.sh"

APP_BUNDLE="$ROOT_DIR/dist/NewIcon.app"
codesign --verify --deep --strict "$APP_BUNDLE"

VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$APP_BUNDLE/Contents/Info.plist")"
ARCH="$(uname -m)"

DMG_PATH="$ROOT_DIR/dist/NewIcon-${VERSION}-${ARCH}.dmg"
PKG_PATH="$ROOT_DIR/dist/NewIcon-${VERSION}-${ARCH}.pkg"
CHECKSUM_PATH="$ROOT_DIR/dist/SHA256SUMS.txt"

DMG_STAGING="$ROOT_DIR/.build/dmg-staging"
PKG_ROOT="$ROOT_DIR/.build/pkg-root"
TMP_PKG_DIR="$ROOT_DIR/.build/pkg-tmp"

rm -rf "$DMG_STAGING" "$PKG_ROOT" "$TMP_PKG_DIR"
mkdir -p "$DMG_STAGING" "$PKG_ROOT" "$TMP_PKG_DIR"

ditto "$APP_BUNDLE" "$DMG_STAGING/NewIcon.app"
ln -s /Applications "$DMG_STAGING/Applications"

rm -f "$DMG_PATH"
hdiutil create \
    -volname "NewIcon ${VERSION}" \
    -srcfolder "$DMG_STAGING" \
    -ov \
    -format UDZO \
    "$DMG_PATH"
hdiutil verify "$DMG_PATH"

ditto "$APP_BUNDLE" "$PKG_ROOT/NewIcon.app"
pkgbuild --analyze --root "$PKG_ROOT" "$TMP_PKG_DIR/components.plist"
/usr/libexec/PlistBuddy -c "Set :0:BundleIsRelocatable false" "$TMP_PKG_DIR/components.plist"

pkgbuild \
    --root "$PKG_ROOT" \
    --component-plist "$TMP_PKG_DIR/components.plist" \
    --identifier "local.newicon.app" \
    --version "$VERSION" \
    --install-location "/Applications" \
    "$TMP_PKG_DIR/NewIcon-component.pkg"

cat > "$TMP_PKG_DIR/distribution.xml" <<EOF
<?xml version="1.0" encoding="utf-8"?>
<installer-gui-script minSpecVersion="2">
    <title>NewIcon ${VERSION}</title>
    <options customize="never" require-scripts="false" hostArchitectures="${ARCH}"/>
    <domains enable_anywhere="false" enable_currentUserHome="false" enable_localSystem="true"/>
    <choices-outline>
        <line choice="default">
            <line choice="local.newicon.app"/>
        </line>
    </choices-outline>
    <choice id="default"/>
    <choice id="local.newicon.app" visible="false">
        <pkg-ref id="local.newicon.app"/>
    </choice>
    <pkg-ref id="local.newicon.app" version="${VERSION}" onConclusion="none">NewIcon-component.pkg</pkg-ref>
</installer-gui-script>
EOF

rm -f "$PKG_PATH"
productbuild \
    --distribution "$TMP_PKG_DIR/distribution.xml" \
    --package-path "$TMP_PKG_DIR" \
    "$PKG_PATH"

(cd "$ROOT_DIR/dist" && shasum -a 256 "$(basename "$DMG_PATH")" "$(basename "$PKG_PATH")" > "$CHECKSUM_PATH")

rm -rf "$DMG_STAGING" "$PKG_ROOT" "$TMP_PKG_DIR"

echo "PACKAGED_DMG: $DMG_PATH"
echo "PACKAGED_PKG: $PKG_PATH"
echo "CHECKSUMS: $CHECKSUM_PATH"
