#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "Installing XcodeGen via Homebrew..."
  brew install xcodegen
fi

echo "Xcode version:"
xcodebuild -version

echo "1. Generating Xcode project..."
xcodegen generate

echo "2. Building iOS archive..."
rm -rf build
mkdir -p build
set +e
xcodebuild \
  -project DeviceMonitor.xcodeproj \
  -scheme DeviceMonitor \
  -configuration Release \
  -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGNING_ALLOWED=NO \
  ONLY_ACTIVE_ARCH=NO \
  -archivePath build/DeviceMonitor.xcarchive \
  clean archive 2>&1 | tee build/xcodebuild.log
XCODE_STATUS=${PIPESTATUS[0]}
set -e

if [ "$XCODE_STATUS" -ne 0 ]; then
  echo "================ XCODEBUILD ERRORS ================"
  grep -nE "error:|fatal error:" build/xcodebuild.log | tail -n 30 || true
  echo "==================================================="
  exit "$XCODE_STATUS"
fi

echo "3. Packaging unsigned .ipa (for AltStore / Sideloadly / Xcode signing)..."
rm -rf build/Payload build/DeviceMonitor.ipa
mkdir -p build/Payload
cp -r build/DeviceMonitor.xcarchive/Products/Applications/DeviceMonitor.app build/Payload/
(cd build && zip -qry DeviceMonitor.ipa Payload)

echo "Done! Output IPA: ios-app/build/DeviceMonitor.ipa"
