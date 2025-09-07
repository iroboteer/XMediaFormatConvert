#!/bin/bash

# 测试图片转换脚本
# 用于测试 XMediaFormatConvert 应用程序的转换功能

echo "🧪 开始测试图片转换功能..."

# 创建测试目录
TEST_DIR="./test_images"
OUTPUT_DIR="./test_output"

echo "📁 创建测试目录..."
mkdir -p "$TEST_DIR"
mkdir -p "$OUTPUT_DIR"

# 创建一些测试图片（使用sips命令）
echo "🖼️  创建测试图片..."

# 创建一个简单的测试图片
sips -s format png -s formatOptions 100 -z 100 100 /System/Library/Desktop\ Pictures/Solid\ Colors/Solid\ Gray\ Pro\ Ultra\ Dark.png --out "$TEST_DIR/test1.png" 2>/dev/null || echo "无法创建PNG测试图片"

# 创建另一个测试图片
sips -s format jpeg -s formatOptions 90 -z 150 150 /System/Library/Desktop\ Pictures/Solid\ Colors/Solid\ Gray\ Pro\ Ultra\ Dark.png --out "$TEST_DIR/test2.jpg" 2>/dev/null || echo "无法创建JPEG测试图片"

# 检查是否成功创建了测试图片
if [ -f "$TEST_DIR/test1.png" ] || [ -f "$TEST_DIR/test2.jpg" ]; then
    echo "✅ 测试图片创建成功"
    echo "📂 测试目录: $TEST_DIR"
    echo "📂 输出目录: $OUTPUT_DIR"
    echo ""
    echo "🎯 现在请："
    echo "1. 运行应用程序: ./run.sh"
    echo "2. 选择文件夹: $TEST_DIR"
    echo "3. 选择目标格式（如PNG或JPEG）"
    echo "4. 点击'开始转换'"
    echo "5. 检查输出目录是否创建了转换后的文件"
    echo ""
    echo "🔍 转换完成后，请检查以下位置："
    echo "   - 源文件夹同级目录应该有一个名为 'test_images_Converted' 的文件夹"
    echo "   - 该文件夹中应该包含转换后的图片文件"
else
    echo "❌ 无法创建测试图片，请手动创建一些图片文件进行测试"
    echo "📁 请将一些图片文件放入: $TEST_DIR"
fi

echo ""
echo "📋 测试完成后，可以运行以下命令清理测试文件："
echo "   rm -rf $TEST_DIR $OUTPUT_DIR"
