#!/usr/bin/env bash
set -euo pipefail

SCHEME="MthongiosvnIPA"
PROJECT="MthongiosvnIPA.xcodeproj"
ARCHIVE_PATH="build/MthongiosvnIPA.xcarchive"
PAYLOAD_DIR="build/export/Payload"
IPA_PATH="build/MthongiosvnIPA.ipa"

rm -rf build
mkdir -p "$PAYLOAD_DIR"

xcodebuild archive \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -configuration Release \
  -destination "generic/platform=iOS" \
  -archivePath "$ARCHIVE_PATH" \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGNING_ALLOWED=NO

cp -R "$ARCHIVE_PATH/Products/Applications/$SCHEME.app" "$PAYLOAD_DIR/"
(cd build/export && zip -qry "../MthongiosvnIPA.ipa" Payload)
test -f "$IPA_PATH"
echo "DONE: $IPA_PATH"
