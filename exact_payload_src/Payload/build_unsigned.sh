#!/usr/bin/env bash
set -euo pipefail

APP_NAME="TunUnityFS"
SCHEME="TunUnityFS"
PROJECT="TunUnityFS.xcodeproj"
DERIVED_DATA="build_derived"
OUT_IPA="${APP_NAME}.ipa"

echo "==> 1. Sinh file ${PROJECT} bằng XcodeGen..."
xcodegen generate

echo "==> 2. Build unsigned .app cho iOS (iphoneos arm64)..."
xcodebuild clean build \
  -project "${PROJECT}" \
  -scheme "${SCHEME}" \
  -configuration Release \
  -sdk iphoneos \
  -arch arm64 \
  -derivedDataPath "${DERIVED_DATA}" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  AD_HOC_CODE_SIGNING_ALLOWED=YES

echo "==> 3. Tìm tệp ${APP_NAME}.app trong DerivedData..."
APP_PATH=$(find "${DERIVED_DATA}/Build/Products" -maxdepth 3 -name "${APP_NAME}.app" -type d | head -n 1)

if [ -z "${APP_PATH}" ] || [ ! -d "${APP_PATH}" ]; then
  echo "❌ LỖI: Không tìm thấy tệp ${APP_NAME}.app!"
  find "${DERIVED_DATA}" -maxdepth 4
  exit 1
fi

echo "✅ Đã tìm thấy tệp .app tại: ${APP_PATH}"

echo "==> 4. Đóng gói Payload -> ${OUT_IPA}..."
rm -rf Payload "${OUT_IPA}"
mkdir -p Payload
cp -R "${APP_PATH}" "Payload/${APP_NAME}.app"
zip -qry "${OUT_IPA}" Payload
rm -rf Payload

echo "🎉 Hoàn tất xuất file: ${OUT_IPA} ($(du -h "${OUT_IPA}" | cut -f1))"
