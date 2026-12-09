#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
OUTPUT=$(mktemp -d /tmp/wordly-swift-tests.XXXXXX)
trap 'rm -rf "$OUTPUT"' EXIT
xcrun swiftc "$ROOT/ios/WordlyWidget/WordCatalog.swift" "$ROOT/ios/WordlyWidgetTests/main.swift" -o "$OUTPUT/test"
"$OUTPUT/test" "$ROOT"
