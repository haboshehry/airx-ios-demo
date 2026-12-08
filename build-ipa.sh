#!/usr/bin/env bash
# Builds an *unsigned* IPA from the SwiftPM app. Run on macOS (or a macOS CI runner).
# Sideloadly / AltStore re-signs it with your Apple ID at install time.
set -euo pipefail
cd "$(dirname "$0")"

SDK=$(xcrun --sdk iphoneos --show-sdk-path)
TRIPLE=arm64-apple-ios17.0

echo "==> swift build ($TRIPLE)"
swift build -c release --triple "$TRIPLE" --sdk "$SDK"
BIN_DIR=$(swift build -c release --triple "$TRIPLE" --sdk "$SDK" --show-bin-path)
echo "bin: $BIN_DIR"

APP=build/Payload/AirX.app
rm -rf build
mkdir -p "$APP"

cp "$BIN_DIR/AirXDemo" "$APP/AirX"
cp Info.plist "$APP/Info.plist"

# Settings.bundle-free, asset-free: everything is drawn in code.
/usr/libexec/PlistBuddy -c "Set :CFBundleExecutable AirX" "$APP/Info.plist"

echo "==> packaging"
(cd build && zip -qry ../AirX-unsigned.ipa Payload)

ls -lh AirX-unsigned.ipa
echo "OK: $(pwd)/AirX-unsigned.ipa"
