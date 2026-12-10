#!/bin/bash
set -e

PROJECT_NAME="CHPTBIGCHANGREAD"
SCHEME_NAME="CHPTBIGCHANGREAD"
BUILD_DIR="build"

rm -rf "$BUILD_DIR" Payload "$PROJECT_NAME.ipa"
mkdir -p "$BUILD_DIR"

xcodebuild -project "$PROJECT_NAME.xcodeproj" \
    -scheme "$SCHEME_NAME" \
    -configuration Release \
    -sdk iphoneos \
    -derivedDataPath "$BUILD_DIR/DerivedData" \
    CODE_SIGNING_ALLOWED=NO \
    CODE_SIGNING_REQUIRED=NO \
    CODE_SIGN_IDENTITY="" \
    build

APP_PATH=$(find "$BUILD_DIR/DerivedData" -name "*.app" -type d | head -n 1)
mkdir -p Payload
cp -R "$APP_PATH" "Payload/$PROJECT_NAME.app"

if [ -f "CHPTBIGCHANGREAD/Resources/MenuLogo.png" ]; then
    cp -f "CHPTBIGCHANGREAD/Resources/MenuLogo.png" "Payload/$PROJECT_NAME.app/MenuLogo.png"
fi

if [ -f "CHPTBIGCHANGREAD/Resources/Patches/AIMHEAD FFVN.3105" ]; then
    mkdir -p "Payload/$PROJECT_NAME.app/Patches"
    cp -f "CHPTBIGCHANGREAD/Resources/Patches/AIMHEAD FFVN.3105" "Payload/$PROJECT_NAME.app/Patches/AIMHEAD FFVN.3105"
fi

if [ -f "Resources/ents.plist" ] && command -v ldid >/dev/null 2>&1; then
    ldid -SResources/ents.plist "Payload/$PROJECT_NAME.app/$PROJECT_NAME"
fi
chmod +x "Payload/$PROJECT_NAME.app/$PROJECT_NAME" || true
zip -qry "$PROJECT_NAME.ipa" Payload
ls -lh "$PROJECT_NAME.ipa"
