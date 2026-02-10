#!/bin/bash
set -e

APP_NAME="SwiftNotificationsMCP"
BUNDLE_DIR=".build/${APP_NAME}.app"

# Build release binary
swift build -c release

# Create .app bundle structure
rm -rf "${BUNDLE_DIR}"
mkdir -p "${BUNDLE_DIR}/Contents/MacOS"

# Copy binary and Info.plist
cp .build/arm64-apple-macosx/release/swift-notifications "${BUNDLE_DIR}/Contents/MacOS/swift-notifications"
cp Sources/Info.plist "${BUNDLE_DIR}/Contents/Info.plist"

# Ad-hoc codesign (required for notification permissions)
codesign --force --sign - "${BUNDLE_DIR}"

echo "Built ${BUNDLE_DIR}"
echo "Binary: ${BUNDLE_DIR}/Contents/MacOS/swift-notifications"
