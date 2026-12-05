#!/bin/bash
set -euo pipefail
sdk="${1:-iphoneos}"
out="build/$sdk"
mkdir -p "$out"
python3 scripts/identity.py "$out/P14Identity.h"
if [[ "$sdk" == iphoneos ]]; then
  target="arm64-apple-ios13.0"
else
  target="$(uname -m)-apple-ios15.0-simulator"
fi
xcrun --sdk "$sdk" clang -target "$target" -isysroot "$(xcrun --sdk "$sdk" --show-sdk-path)" \
  -I"$out" -fobjc-arc -fvisibility=hidden -O2 -dynamiclib \
  -framework Foundation -framework UIKit -framework CoreGraphics -framework CoreText \
  -framework Metal -framework QuartzCore -framework WebKit -weak_framework PhotosUI -weak_framework Photos \
  -install_name @rpath/P14Menu.dylib P14Menu.m -o "$out/P14Menu.dylib"
codesign --force --sign - "$out/P14Menu.dylib"
codesign --verify --strict "$out/P14Menu.dylib"
if [[ "$sdk" == iphoneos ]]; then
  python3 scripts/manifest.py --release "$out/P14Menu.dylib" > "$out/manifest.json"
  cat "$out/manifest.json"
fi
