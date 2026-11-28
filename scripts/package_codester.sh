#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST_DIR="$ROOT_DIR/dist/codester"
STAGE_DIR="$DIST_DIR/.stage"
ZIP_NAME="flutter-lab-code-compiler-v1.0.0.zip"

echo "==> Running flutter analyze & flutter test..."
cd "$ROOT_DIR"
flutter analyze
flutter test

echo "==> Preparing staging directory..."
rm -rf "$STAGE_DIR"
mkdir -p "$STAGE_DIR/source_code" "$STAGE_DIR/documentation"

rsync -a \
  --exclude='.git/' \
  --exclude='.dart_tool/' \
  --exclude='.idea/' \
  --exclude='build/' \
  --exclude='dist/' \
  --exclude='1.png' \
  --exclude='2.png' \
  --exclude='ios/Pods/' \
  --exclude='ios/.symlinks/' \
  --exclude='android/.gradle/' \
  "$ROOT_DIR/" "$STAGE_DIR/source_code/"

cp "$DIST_DIR/documentation/index.html" "$STAGE_DIR/documentation/index.html"
cp "$DIST_DIR/README.txt" "$STAGE_DIR/README.txt"
cp "$DIST_DIR/CHANGELOG.txt" "$STAGE_DIR/CHANGELOG.txt"
cp "$DIST_DIR/LICENSE.txt" "$STAGE_DIR/LICENSE.txt"

echo "==> Creating $DIST_DIR/$ZIP_NAME..."
rm -f "$DIST_DIR/$ZIP_NAME"
(cd "$STAGE_DIR" && zip -qr "$DIST_DIR/$ZIP_NAME" .)
rm -rf "$STAGE_DIR"

echo "==> Done! Package created at: $DIST_DIR/$ZIP_NAME"
ls -lh "$DIST_DIR/$ZIP_NAME"
