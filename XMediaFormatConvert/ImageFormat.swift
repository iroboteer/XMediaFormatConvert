//
//  ImageFormat.swift
//  XMediaFormatConvert
//
//  Created by andy brooks on 2025/9/7.
//

import Foundation
import CoreGraphics
import ImageIO

/// 支持的图片格式枚举
enum ImageFormat: String, CaseIterable, Identifiable {
    case jpg = "jpg"
    case png = "png"
    case bmp = "bmp"
    case tiff = "tiff"
    case gif = "gif"
    case webp = "webp"
    case heic = "heic"
    
    var id: String { rawValue }
    
    /// 格式的显示名称
    var displayName: String {
        switch self {
        case .jpg: return "JPEG"
        case .png: return "PNG"
        case .bmp: return "BMP"
        case .tiff: return "TIFF"
        case .gif: return "GIF"
        case .webp: return "WebP"
        case .heic: return "HEIC"
        }
    }
    
    /// 格式的文件扩展名
    var fileExtension: String {
        return rawValue
    }
    
    /// 获取对应的UTI (Uniform Type Identifier)
    var uti: String {
        switch self {
        case .jpg: return "public.jpeg"
        case .png: return "public.png"
        case .bmp: return "public.bmp"
        case .tiff: return "public.tiff"
        case .gif: return "com.compuserve.gif"
        case .webp: return "org.webmproject.webp"
        case .heic: return "public.heic"
        }
    }
    
    /// 获取对应的CGImageDestination类型
    var destinationType: CFString {
        switch self {
        case .jpg: return "public.jpeg" as CFString
        case .png: return "public.png" as CFString
        case .bmp: return "public.bmp" as CFString
        case .tiff: return "public.tiff" as CFString
        case .gif: return "com.compuserve.gif" as CFString
        case .webp: return "public.png" as CFString // WebP可能不支持，使用PNG作为替代
        case .heic: return "public.heic" as CFString
        }
    }
    
    /// 从文件扩展名创建格式
    static func from(fileExtension: String) -> ImageFormat? {
        let ext = fileExtension.lowercased()
        return ImageFormat.allCases.first { $0.fileExtension == ext }
    }
    
    /// 从UTI创建格式
    static func from(uti: String) -> ImageFormat? {
        return ImageFormat.allCases.first { $0.uti == uti }
    }
}

/// 图片文件信息
struct ImageFileInfo: Identifiable {
    let id = UUID()
    let url: URL
    let name: String
    let size: Int64
    let format: ImageFormat?
    let creationDate: Date?
    
    /// 文件大小的人类可读格式
    var formattedSize: String {
        return ByteCountFormatter.string(fromByteCount: size, countStyle: .file)
    }
    
    /// 创建日期的人类可读格式
    var formattedDate: String {
        guard let date = creationDate else { return "未知" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

/// 转换结果
struct ConversionResult: Identifiable {
    let id = UUID()
    let sourceFile: ImageFileInfo
    let targetFormat: ImageFormat
    let success: Bool
    let outputURL: URL?
    let error: Error?
    let processingTime: TimeInterval
    
    var isSuccess: Bool { success }
    var errorMessage: String? {
        guard let error = error else { return nil }
        return error.localizedDescription
    }
}

/// 批量转换结果
struct BatchConversionResult {
    let totalFiles: Int
    let successfulConversions: Int
    let failedConversions: Int
    let results: [ConversionResult]
    let totalProcessingTime: TimeInterval
    let outputDirectory: URL
    
    var successRate: Double {
        guard totalFiles > 0 else { return 0 }
        return Double(successfulConversions) / Double(totalFiles)
    }
    
    var formattedProcessingTime: String {
        return String(format: "%.2f秒", totalProcessingTime)
    }
}
