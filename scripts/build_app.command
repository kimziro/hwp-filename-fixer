#!/bin/sh
set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
APP_NAME="HWP Filename Fixer"
BUILD_DIR="$ROOT/build"
APP_DIR="$BUILD_DIR/$APP_NAME.app"
TMP_DIR="$(mktemp -d)"
TMP_APP_DIR="$TMP_DIR/$APP_NAME.app"
MACOS_DIR="$TMP_APP_DIR/Contents/MacOS"
RESOURCES_DIR="$TMP_APP_DIR/Contents/Resources"
trap 'rm -rf "$TMP_DIR"' EXIT

case "$(xcode-select -p 2>/dev/null || true)" in
  *Xcode.app*)
    ;;
  *)
    echo "Full Xcode is required to build the SwiftUI app." >&2
    echo "Install Xcode, open it once, then select it with xcode-select." >&2
    exit 1
    ;;
esac

rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"

xcrun --sdk macosx swiftc "$ROOT/Sources/HWPFilenameFixer.swift" \
  -parse-as-library \
  -o "$MACOS_DIR/$APP_NAME" \
  -framework SwiftUI \
  -framework AppKit \
  -framework Foundation

cp "$ROOT/Info.plist" "$TMP_APP_DIR/Contents/Info.plist"
if [ -f "$ROOT/Assets/AppIcon/HWPFilenameFixer.icns" ]; then
  cp "$ROOT/Assets/AppIcon/HWPFilenameFixer.icns" "$RESOURCES_DIR/HWPFilenameFixer.icns"
fi
chmod +x "$MACOS_DIR/$APP_NAME"
xattr -cr "$TMP_APP_DIR" 2>/dev/null || true

if ! command -v codesign >/dev/null 2>&1; then
  echo "codesign command not found" >&2
  exit 1
fi

codesign --force --deep --sign - \
  --entitlements "$ROOT/HWPFilenameFixer.entitlements" \
  "$TMP_APP_DIR"

ditto --noextattr --noqtn "$TMP_APP_DIR" "$APP_DIR"
xattr -cr "$APP_DIR" 2>/dev/null || true
xattr -c "$APP_DIR" 2>/dev/null || true
find "$APP_DIR" -exec xattr -d com.apple.FinderInfo {} \; 2>/dev/null || true
find "$APP_DIR" -exec xattr -d com.apple.ResourceFork {} \; 2>/dev/null || true
codesign --verify --deep --strict --verbose=2 "$APP_DIR"
echo "$APP_DIR"
