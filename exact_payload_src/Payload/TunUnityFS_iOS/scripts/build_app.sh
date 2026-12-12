#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PROJECT="$ROOT/TunUnityFS.xcodeproj"
SCHEME="TunUnityFS"
DERIVED="$ROOT/build/DerivedData"
APP="$DERIVED/Build/Products/Release-iphoneos/TunUnityFS.app"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "LỖI: Script này cần macOS và Xcode để tạo .app."
  exit 1
fi
if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "LỖI: Không tìm thấy xcodebuild. Hãy cài Xcode."
  exit 1
fi

echo "[1/3] Build ứng dụng iOS..."
xcodebuild \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -configuration Release \
  -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  -derivedDataPath "$DERIVED" \
  CODE_SIGNING_ALLOWED=NO \
  build

if [[ ! -d "$APP" ]]; then
  echo "LỖI: Xcode không tạo được TunUnityFS.app tại: $APP"
  exit 1
fi

EXECUTABLE=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$APP/Info.plist")
if [[ ! -f "$APP/$EXECUTABLE" ]]; then
  echo "LỖI: Thiếu file thực thi $EXECUTABLE trong .app"
  exit 1
fi

echo "[2/3] Kiểm tra Info.plist và executable: OK"
echo "[3/3] .app đã được tạo:"
echo "$APP"
