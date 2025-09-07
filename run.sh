#!/bin/bash

# 运行脚本
# 用于运行 XMediaFormatConvert macOS 应用程序

set -e

echo "🚀 启动 XMediaFormatConvert..."

# 检查是否在正确的目录
if [ ! -f "XMediaFormatConvert.xcodeproj/project.pbxproj" ]; then
    echo "❌ 错误: 请在项目根目录运行此脚本"
    exit 1
fi

# 检查应用程序是否存在
APP_PATH="./DerivedData/Build/Products/Release/XMediaFormatConvert.app"

if [ ! -d "$APP_PATH" ]; then
    echo "📦 应用程序不存在，开始构建..."
    ./build.sh
fi

# 启动应用程序
echo "🎯 启动应用程序..."
open "$APP_PATH"

echo "✅ 应用程序已启动!"
