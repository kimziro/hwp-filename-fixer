#!/bin/sh
set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TEST_BINARY="$(mktemp /private/tmp/HWPFilenameFixerTests.XXXXXX)"
trap 'rm -f "$TEST_BINARY"' EXIT

xcrun --sdk macosx swiftc \
  -D TEST \
  -parse-as-library \
  "$ROOT/Sources/HWPFilenameFixer.swift" \
  -o "$TEST_BINARY"

"$TEST_BINARY"
