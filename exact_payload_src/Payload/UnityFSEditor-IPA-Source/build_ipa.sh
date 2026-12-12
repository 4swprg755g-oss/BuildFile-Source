#!/usr/bin/env bash
set -euo pipefail

PROJECT_NAME="UnityFSEditor"
SCHEME="UnityFSEditor"
BUILD_DIR="./build"
ARCHIVE_PATH="${BUILD_DIR}/${PROJECT_NAME}.xcarchive"
PAYLOAD_DIR="${BUILD_DIR}/Payload"
IPA_OUTPUT="./${PROJECT_NAME}.ipa"

echo "==> Dọn dẹp thư mục build cũ..."
rm -rf "${BUILD_DIR}" "${IPA_OUTPUT}"
mkdir -p "${PAYLOAD_DIR}"

echo "==> Đang biên dịch ứng dụng iOS (Release - arm64, không yêu cầu chứng chỉ ký)..."
xcodebuild archive \
  -project "${PROJECT_NAME}.xcodeproj" \
  -scheme "${SCHEME}" \
  -configuration Release \
  -sdk iphoneos \
  -destination "generic/platform=iOS" \
  -archivePath "${ARCHIVE_PATH}" \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGNING_ALLOWED=NO

APP_PATH="${ARCHIVE_PATH}/Products/Applications/${PROJECT_NAME}.app"
if [ ! -d "${APP_PATH}" ]; then
  echo "Lỗi: Không tìm thấy ${APP_PATH}"
  exit 1
fi

echo "==> Đang đóng gói Payload -> ${IPA_OUTPUT}..."
cp -R "${APP_PATH}" "${PAYLOAD_DIR}/"
(cd "${BUILD_DIR}" && zip -qry "../${PROJECT_NAME}.ipa" Payload)

echo "==> Hoàn tất! File IPA đã được tạo tại: ${IPA_OUTPUT}"
