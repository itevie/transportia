
#!/usr/bin/env bash
set -e

FLUTTER_DIR="/home/isabella/Documents/projects/flutter/transportia"
TARGET_DIR="/home/isabella/Documents/projects/rust/transportia/client/web"

echo "Building Flutter Web..."
cd "$FLUTTER_DIR"
flutter build web

echo "Removing existing web directory..."
rm -rf "$TARGET_DIR"

echo "Copying new web build..."
mkdir -p "$TARGET_DIR"
cp -a "$FLUTTER_DIR/build/web/." "$TARGET_DIR/"
