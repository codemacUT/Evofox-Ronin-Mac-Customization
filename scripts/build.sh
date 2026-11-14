#!/bin/bash
set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
ROOT_DIR="$( cd "$SCRIPT_DIR/.." && pwd )"
APP_BUNDLE="$ROOT_DIR/EvoFox Ronin.app"
MACOS_DIR="$APP_BUNDLE/Contents/MacOS"
RESOURCES_DIR="$APP_BUNDLE/Contents/Resources"

echo "==> Building EvoFox Ronin for macOS (Apple Silicon)..."

mkdir -p "$MACOS_DIR"
mkdir -p "$RESOURCES_DIR"

# Copy resources into app bundle
cp "$ROOT_DIR/src/Resources/"* "$RESOURCES_DIR/"

# Compile Swift sources
swiftc -O -target arm64-apple-macos13.0 \
  -framework SwiftUI \
  -framework AppKit \
  -framework IOKit \
  -framework AVFoundation \
  -framework AudioToolbox \
  "$ROOT_DIR/src/Sources/SkeuoTheme.swift" \
  "$ROOT_DIR/src/Sources/SkeuoAudio.swift" \
  "$ROOT_DIR/src/Sources/ProfileManager.swift" \
  "$ROOT_DIR/src/Sources/KeyboardBridge.swift" \
  "$ROOT_DIR/src/Sources/Views/DisconnectedStandbyView.swift" \
  "$ROOT_DIR/src/Sources/Views/LightingView.swift" \
  "$ROOT_DIR/src/Sources/Views/KeyRemapView.swift" \
  "$ROOT_DIR/src/Sources/Views/KeyTesterView.swift" \
  "$ROOT_DIR/src/Sources/Views/MacrosView.swift" \
  "$ROOT_DIR/src/Sources/Views/SettingsView.swift" \
  "$ROOT_DIR/src/Sources/ContentView.swift" \
  "$ROOT_DIR/src/Sources/main.swift" \
  -o "$MACOS_DIR/EvoFox Ronin"

# Clean xattrs and codesign
xattr -cr "$APP_BUNDLE"
codesign --force --deep --sign - "$APP_BUNDLE"

echo "==> Build successful: $APP_BUNDLE"
