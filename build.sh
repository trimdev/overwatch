#!/bin/sh
# Builds build/Overwatch.app, signed for this Mac only.
set -eu
cd "$(dirname "$0")"
# macOS cannot sign a bundle on a disk that stores attributes in "._" files, so sign it elsewhere.
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
app="$stage/Overwatch.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" build
cp -X Overwatch.icns "$app/Contents/Resources/"
blood build overwatch.main --opt z --lto full -o "$app/Contents/MacOS/Overwatch"
version=$(sed -n 's/^    version: "\(.*\)"$/\1/p' package.blood)
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key><string>local.overwatch</string>
    <key>CFBundleName</key><string>Overwatch</string>
    <key>CFBundleExecutable</key><string>Overwatch</string>
    <key>CFBundleIconFile</key><string>Overwatch</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>$version</string>
    <key>CFBundleVersion</key><string>$version</string>
    <key>LSMinimumSystemVersion</key><string>15.0</string>
    <key>LSUIElement</key><true/>
    <key>NSHighResolutionCapable</key><true/>
    <key>NSLocalNetworkUsageDescription</key><string>Overwatch shows the vital signs of your other Mac, over SSH.</string>
</dict>
</plist>
PLIST
codesign --force --sign - "$app"
codesign --verify --strict "$app"
rm -rf build/Overwatch.app
cp -RX "$app" build/
echo "Created $PWD/build/Overwatch.app"
