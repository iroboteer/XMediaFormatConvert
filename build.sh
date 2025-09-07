#!/bin/bash

# 构建脚本
# 用于构建 XMediaFormatConvert macOS 应用程序

set -e

echo "🚀 开始构建 XMediaFormatConvert..."

# 检查是否在正确的目录
if [ ! -f "XMediaFormatConvert.xcodeproj/project.pbxproj" ]; then
    echo "❌ 错误: 请在项目根目录运行此脚本"
    exit 1
fi

# 清理之前的构建
echo "🧹 清理之前的构建..."
xcodebuild clean -project XMediaFormatConvert.xcodeproj -scheme XMediaFormatConvert

# 构建应用程序
echo "🔨 构建应用程序..."
xcodebuild build \
    -project XMediaFormatConvert.xcodeproj \
    -scheme XMediaFormatConvert \
    -configuration Release \
    -derivedDataPath ./DerivedData

# 检查构建是否成功
if [ $? -eq 0 ]; then
    echo "✅ 构建成功!"
    echo "📦 应用程序位置: ./DerivedData/Build/Products/Release/XMediaFormatConvert.app"
else
    echo "❌ 构建失败!"
    exit 1
fi

echo "🎉 构建完成!"
