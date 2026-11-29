#!/usr/bin/env bash
set -euo pipefail

APP_NAME="MthongiosvnIPA"
SCHEME="MthongiosvnIPA"
BUILD_DIR="./build"
ARCHIVE_PATH="$BUILD_DIR/$APP_NAME.xcarchive"
PAYLOAD_DIR="$BUILD_DIR/Payload"

if command -v xcodegen >/dev/null 2>&1; then
    xcodegen generate
fi

rm -rf "$BUILD_DIR"
mkdir -p "$PAYLOAD_DIR"

xcodebuild clean archive \
    -project "$APP_NAME.xcodeproj" \
    -scheme "$SCHEME" \
    -configuration Release \
    -sdk iphoneos \
    -archivePath "$ARCHIVE_PATH" \
    CODE_SIGN_IDENTITY="" \
    CODE_SIGNING_REQUIRED=NO \
    CODE_SIGNING_ALLOWED=NO \
    AD_HOC_CODE_SIGNING_ALLOWED=YES

APP_BUNDLE=$(find "$ARCHIVE_PATH/Products/Applications" -name "*.app" | head -n 1)
cp -R "$APP_BUNDLE" "$PAYLOAD_DIR/"
cd "$BUILD_DIR"
zip -qry "MthongiosvnIPA.ipa" Payload
cd - >/dev/null
