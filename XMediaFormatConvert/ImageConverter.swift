//
//  ImageConverter.swift
//  XMediaFormatConvert
//
//  Created by andy brooks on 2025/9/7.
//

import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

/// 图片转换器
class ImageConverter: ObservableObject {
    
    /// 转换单个图片文件
    /// - Parameters:
    ///   - sourceFile: 源文件信息
    ///   - targetFormat: 目标格式
    ///   - outputDirectory: 输出目录
    ///   - quality: 压缩质量 (0.0-1.0，仅对JPEG有效)
    /// - Returns: 转换结果
    func convertImage(
        _ sourceFile: ImageFileInfo,
        to targetFormat: ImageFormat,
        outputDirectory: URL,
        quality: Float = 0.9
    ) async -> ConversionResult {
        let startTime = Date()
        
        do {
            // 生成输出文件名
            let outputFileName = generateOutputFileName(
                sourceName: sourceFile.name,
                targetFormat: targetFormat
            )
            let outputURL = outputDirectory.appendingPathComponent(outputFileName)
            
            print("开始转换: \(sourceFile.name) -> \(outputFileName)")
            print("源文件路径: \(sourceFile.url.path)")
            print("输出文件路径: \(outputURL.path)")
            print("源文件URL: \(sourceFile.url)")
            print("输出文件URL: \(outputURL)")
            
            // 执行转换
            try await performConversion(
                from: sourceFile.url,
                to: outputURL,
                targetFormat: targetFormat,
                quality: quality
            )
            
            // 验证文件是否实际创建
            let fileExists = FileManager.default.fileExists(atPath: outputURL.path)
            print("转换成功: \(outputFileName), 文件存在: \(fileExists)")
            
            if fileExists {
                let fileSize = try? FileManager.default.attributesOfItem(atPath: outputURL.path)[.size] as? Int64 ?? 0
                print("输出文件大小: \(fileSize) 字节")
            }
            
            let processingTime = Date().timeIntervalSince(startTime)
            
            return ConversionResult(
                sourceFile: sourceFile,
                targetFormat: targetFormat,
                success: true,
                outputURL: outputURL,
                error: nil,
                processingTime: processingTime
            )
            
        } catch {
            let processingTime = Date().timeIntervalSince(startTime)
            print("转换失败: \(sourceFile.name), 错误: \(error.localizedDescription)")
            
            return ConversionResult(
                sourceFile: sourceFile,
                targetFormat: targetFormat,
                success: false,
                outputURL: nil,
                error: error,
                processingTime: processingTime
            )
        }
    }
    
    /// 批量转换图片文件
    /// - Parameters:
    ///   - sourceFiles: 源文件列表
    ///   - targetFormat: 目标格式
    ///   - outputDirectory: 输出目录
    ///   - quality: 压缩质量
    ///   - progressHandler: 进度回调
    /// - Returns: 批量转换结果
    func convertImages(
        _ sourceFiles: [ImageFileInfo],
        to targetFormat: ImageFormat,
        outputDirectory: URL,
        quality: Float = 0.9,
        progressHandler: @escaping (Int, Int) -> Void = { _, _ in }
    ) async -> BatchConversionResult {
        let startTime = Date()
        var results: [ConversionResult] = []
        var successfulCount = 0
        var failedCount = 0
        
        for (index, sourceFile) in sourceFiles.enumerated() {
            // 更新进度
            progressHandler(index + 1, sourceFiles.count)
            
            // 执行转换
            let result = await convertImage(
                sourceFile,
                to: targetFormat,
                outputDirectory: outputDirectory,
                quality: quality
            )
            
            results.append(result)
            
            if result.success {
                successfulCount += 1
            } else {
                failedCount += 1
            }
        }
        
        let totalProcessingTime = Date().timeIntervalSince(startTime)
        
        return BatchConversionResult(
            totalFiles: sourceFiles.count,
            successfulConversions: successfulCount,
            failedConversions: failedCount,
            results: results,
            totalProcessingTime: totalProcessingTime,
            outputDirectory: outputDirectory
        )
    }
    
    /// 执行实际的图片转换
    private func performConversion(
        from sourceURL: URL,
        to outputURL: URL,
        targetFormat: ImageFormat,
        quality: Float
    ) async throws {
        // 确保输出目录存在
        let outputDirectory = outputURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: outputDirectory, withIntermediateDirectories: true)
        
        // 安全地访问文件资源
        let hasAccess = sourceURL.startAccessingSecurityScopedResource()
        defer {
            if hasAccess {
                sourceURL.stopAccessingSecurityScopedResource()
            }
        }
        
        // 创建图片源，使用Data方式读取以避免路径问题
        let imageData = try Data(contentsOf: sourceURL)
        guard let imageSource = CGImageSourceCreateWithData(imageData as CFData, nil) else {
            throw ImageConversionError.cannotCreateImageSource
        }
        
        // 获取图片信息，包含方向信息
        let imageOptions: [CFString: Any] = [
            kCGImageSourceShouldAllowFloat: true,
            kCGImageSourceCreateThumbnailFromImageIfAbsent: false
        ]
        
        guard let image = CGImageSourceCreateImageAtIndex(imageSource, 0, imageOptions as CFDictionary) else {
            throw ImageConversionError.cannotCreateImage
        }
        
        // 获取图片的方向信息
        let imageProperties = CGImageSourceCopyPropertiesAtIndex(imageSource, 0, nil) as? [CFString: Any]
        let orientation = imageProperties?[kCGImagePropertyOrientation] as? UInt32 ?? 1
        
        print("图片方向信息: \(orientation)")
        
        // 使用更简单的方法处理方向 - 直接使用UIImage
        let orientedImage = fixImageOrientation(image, orientation: orientation)
        
        // 创建图片目标
        guard let imageDestination = CGImageDestinationCreateWithURL(
            outputURL as CFURL,
            targetFormat.destinationType,
            1,
            nil
        ) else {
            throw ImageConversionError.cannotCreateImageDestination
        }
        
        // 设置转换选项
        var options: [CFString: Any] = [:]
        
        // 设置质量（仅对JPEG有效）
        if targetFormat == .jpg {
            options[kCGImageDestinationLossyCompressionQuality] = quality
        }
        
        // 复制元数据
        if let metadata = CGImageSourceCopyPropertiesAtIndex(imageSource, 0, nil) {
            options[kCGImageDestinationMetadata] = metadata
        }
        
        // 添加图片到目标
        CGImageDestinationAddImage(imageDestination, orientedImage, options as CFDictionary)
        
        // 完成转换
        guard CGImageDestinationFinalize(imageDestination) else {
            throw ImageConversionError.conversionFailed
        }
    }
    
    /// 生成输出文件名
    private func generateOutputFileName(sourceName: String, targetFormat: ImageFormat) -> String {
        let nameWithoutExtension = (sourceName as NSString).deletingPathExtension
        return "\(nameWithoutExtension).\(targetFormat.fileExtension)"
    }
    
    /// 修复图片方向 - 使用Core Graphics
    private func fixImageOrientation(_ image: CGImage, orientation: UInt32) -> CGImage {
        // 如果方向是正常的（1），直接返回原图
        if orientation == 1 {
            return image
        }
        
        let width = image.width
        let height = image.height
        
        // 创建颜色空间
        guard let colorSpace = image.colorSpace else { return image }
        
        // 根据方向确定新的尺寸和变换
        let (newWidth, newHeight, transform) = getCorrectTransform(orientation, width: width, height: height)
        
        // 创建位图上下文
        guard let context = CGContext(
            data: nil,
            width: newWidth,
            height: newHeight,
            bitsPerComponent: image.bitsPerComponent,
            bytesPerRow: 0,
            space: colorSpace,
            bitmapInfo: image.bitmapInfo.rawValue
        ) else { return image }
        
        // 应用变换
        context.concatenate(transform)
        
        // 绘制图片
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        
        // 返回调整后的图片
        return context.makeImage() ?? image
    }
    
    /// 获取正确的变换矩阵
    private func getCorrectTransform(_ orientation: UInt32, width: Int, height: Int) -> (Int, Int, CGAffineTransform) {
        switch orientation {
        case 2: // 水平翻转
            return (width, height, CGAffineTransform(scaleX: -1, y: 1).translatedBy(x: -CGFloat(width), y: 0))
        case 3: // 旋转180度
            return (width, height, CGAffineTransform(scaleX: -1, y: -1).translatedBy(x: -CGFloat(width), y: -CGFloat(height)))
        case 4: // 垂直翻转
            return (width, height, CGAffineTransform(scaleX: 1, y: -1).translatedBy(x: 0, y: -CGFloat(height)))
        case 5: // 逆时针90度 + 水平翻转
            return (height, width, CGAffineTransform(rotationAngle: -.pi/2).translatedBy(x: -CGFloat(width), y: 0).scaledBy(x: -1, y: 1))
        case 6: // 逆时针90度
            return (height, width, CGAffineTransform(rotationAngle: -.pi/2).translatedBy(x: -CGFloat(width), y: 0))
        case 7: // 顺时针90度 + 水平翻转
            return (height, width, CGAffineTransform(rotationAngle: .pi/2).translatedBy(x: 0, y: -CGFloat(height)).scaledBy(x: -1, y: 1))
        case 8: // 顺时针90度
            return (height, width, CGAffineTransform(rotationAngle: .pi/2).translatedBy(x: 0, y: -CGFloat(height)))
        default: // 1或其他 - 正常方向
            return (width, height, CGAffineTransform.identity)
        }
    }
    
    /// 创建输出目录
    func createOutputDirectory(for sourceDirectory: URL) -> URL {
        let sourceName = sourceDirectory.lastPathComponent
        
        // 尝试在源目录同级创建，如果失败则使用桌面
        let parentDirectory = sourceDirectory.deletingLastPathComponent()
        let outputDirectoryName = "\(sourceName)_Converted"
        let preferredOutputDirectory = parentDirectory.appendingPathComponent(outputDirectoryName)
        
        // 首先尝试在源目录同级创建
        do {
            try FileManager.default.createDirectory(at: preferredOutputDirectory, withIntermediateDirectories: true)
            print("成功在源目录同级创建输出目录: \(preferredOutputDirectory.path)")
            return preferredOutputDirectory
        } catch {
            print("在源目录同级创建失败: \(error)")
            
            // 如果失败，尝试在桌面创建
            let desktopURL = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first!
            let desktopOutputDirectory = desktopURL.appendingPathComponent(outputDirectoryName)
            
            do {
                try FileManager.default.createDirectory(at: desktopOutputDirectory, withIntermediateDirectories: true)
                print("成功在桌面创建输出目录: \(desktopOutputDirectory.path)")
                return desktopOutputDirectory
            } catch {
                print("在桌面创建也失败: \(error)")
                
                // 最后尝试在Documents目录创建
                let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
                let documentsOutputDirectory = documentsURL.appendingPathComponent(outputDirectoryName)
                
                do {
                    try FileManager.default.createDirectory(at: documentsOutputDirectory, withIntermediateDirectories: true)
                    print("成功在Documents目录创建输出目录: \(documentsOutputDirectory.path)")
                    return documentsOutputDirectory
                } catch {
                    print("在Documents目录创建也失败: \(error)")
                    // 返回桌面目录，让用户手动创建
                    return desktopOutputDirectory
                }
            }
        }
    }
}

/// 图片转换错误类型
enum ImageConversionError: LocalizedError {
    case cannotCreateImageSource
    case cannotCreateImage
    case cannotCreateImageDestination
    case conversionFailed
    case unsupportedFormat
    case fileNotFound
    case permissionDenied
    
    var errorDescription: String? {
        switch self {
        case .cannotCreateImageSource:
            return "无法创建图片源"
        case .cannotCreateImage:
            return "无法创建图片对象"
        case .cannotCreateImageDestination:
            return "无法创建图片目标"
        case .conversionFailed:
            return "图片转换失败"
        case .unsupportedFormat:
            return "不支持的图片格式"
        case .fileNotFound:
            return "文件未找到"
        case .permissionDenied:
            return "没有文件访问权限"
        }
    }
}
