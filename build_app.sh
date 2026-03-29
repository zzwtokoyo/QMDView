#!/bin/bash

# QMDView 构建脚本

set -e

APP_NAME="QMDView"
VERSION="1.0.0"
BUILD_DIR=".build/release"
OUTPUT_DIR="build"

echo "🚀 开始构建 QMDView..."

# 清理旧构建
rm -rf "${OUTPUT_DIR}/${APP_NAME}.app"
mkdir -p "${OUTPUT_DIR}"

# 重新构建
swift build -c release

# 创建 .app 结构
APP_CONTENTS="${OUTPUT_DIR}/${APP_NAME}.app/Contents"
mkdir -p "${APP_CONTENTS}/MacOS"
mkdir -p "${APP_CONTENTS}/Resources"

# 复制可执行文件
cp "${BUILD_DIR}/${APP_NAME}" "${APP_CONTENTS}/MacOS/"

# 创建 Info.plist
cat > "${APP_CONTENTS}/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>zh-CN</string>
    <key>CFBundleExecutable</key>
    <string>${APP_NAME}</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>com.yourname.qmdview</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>${APP_NAME}</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>${VERSION}</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>LSApplicationCategoryType</key>
    <string>public.app-category.productivity</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSSupportsAutomaticGraphicsSwitching</key>
    <true/>
</dict>
</plist>
EOF

# 复制图标（如果存在）
if [ -f "${APP_NAME}.icns" ]; then
    cp "${APP_NAME}.icns" "${APP_CONTENTS}/Resources/AppIcon.icns"
    echo "✅ 图标已复制"
fi

# 签名（ad-hoc 签名）
codesign --force --deep --sign - "${OUTPUT_DIR}/${APP_NAME}.app"

echo "✅ 构建完成: ${OUTPUT_DIR}/${APP_NAME}.app"
echo ""
echo "📦 打包为 zip:"
cd "${OUTPUT_DIR}"
zip -r "${APP_NAME}-v${VERSION}.zip" "${APP_NAME}.app"
echo "✅ 已创建: ${OUTPUT_DIR}/${APP_NAME}-v${VERSION}.zip"
