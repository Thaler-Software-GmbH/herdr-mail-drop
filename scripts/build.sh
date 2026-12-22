#!/bin/sh
# Builds build/Herdr Mail Drop.app (ad-hoc signed, for this Mac's architecture).
set -e
cd "$(dirname "$0")/.."
APP="build/Herdr Mail Drop.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
swiftc -O -swift-version 5 -target "$(uname -m)-apple-macos13.0" helper/Sources/*.swift \
  -o "$APP/Contents/MacOS/herdr-mail-drop"
cp helper/Info.plist "$APP/Contents/Info.plist"
codesign --force --sign - "$APP"
echo "Built $PWD/$APP"
