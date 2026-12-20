#!/bin/sh
set -eu
HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
APP="${1:-$PWD/IINA Play Key.app}"
mkdir -p "$APP/Contents/MacOS"
cp "$HERE/Info.plist" "$APP/Contents/Info.plist"
xcrun clang -fobjc-arc -Wall -Wextra -Wno-unused-parameter -framework Cocoa -framework ApplicationServices "$HERE/main.m" -o "$APP/Contents/MacOS/IINA Play Key"
codesign --force --sign - "$APP"
