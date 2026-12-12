#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PROJECT="$ROOT/TunUnityFS.xcodeproj"
SCHEME="TunUnityFS"
ARCHIVE="$ROOT/build/TunUnityFS.xcarchive"
EXPORT_DIR="$ROOT/build/ipa"
EXPORT_PLIST="$ROOT/ExportOptions.plist"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "LỖI: Cần macOS và Xcode để ký/xuất IPA."
  exit 1
fi
if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "LỖI: Không tìm thấy xcodebuild. Hãy cài Xcode."
  exit 1
fi

if [[ ! -f "$EXPORT_PLIST" ]]; then
  echo "LỖI: Thiếu $EXPORT_PLIST"
  echo "Hãy sao chép ExportOptions.example.plist thành ExportOptions.plist và chỉnh method/teamID."
  exit 1
fi

TEAM_ID="${TEAM_ID:-}"
if [[ -z "$TEAM_ID" ]]; then
  echo "LỖI: Chưa đặt TEAM_ID."
  echo "Ví dụ: TEAM_ID=ABCDE12345 ./scripts/sign_ipa.sh"
  exit 1
fi

echo "[1/3] Kiểm tra .app hiện có..."
APP="$ROOT/build/DerivedData/Build/Products/Release-iphoneos/TunUnityFS.app"
if [[ ! -d "$APP" ]]; then
  echo "Chưa có .app; tự động gọi build_app.sh để tạo..."
  "$ROOT/scripts/build_app.sh"
fi
if [[ ! -d "$APP" ]]; then
  echo "LỖI: Không tạo được .app. Dừng ký để tránh tạo IPA lỗi."
  exit 1
fi

echo "[2/3] Archive và ký bằng cấu hình Xcode..."
rm -rf "$ARCHIVE" "$EXPORT_DIR"
mkdir -p "$EXPORT_DIR"

xcodebuild \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath "$ARCHIVE" \
  -allowProvisioningUpdates \
  DEVELOPMENT_TEAM="$TEAM_ID" \
  CODE_SIGN_STYLE=Automatic \
  archive

echo "[3/3] Export IPA..."
xcodebuild \
  -exportArchive \
  -archivePath "$ARCHIVE" \
  -exportPath "$EXPORT_DIR" \
  -exportOptionsPlist "$EXPORT_PLIST" \
  -allowProvisioningUpdates

IPA="$(find "$EXPORT_DIR" -maxdepth 1 -name '*.ipa' -print -quit)"
if [[ -z "$IPA" ]]; then
  echo "LỖI: Xcode không tạo ra IPA. Kiểm tra Signing & Capabilities và ExportOptions.plist."
  exit 1
fi

echo "HOÀN TẤT: $IPA"
