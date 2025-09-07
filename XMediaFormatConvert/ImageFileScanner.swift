//
//  ImageFileScanner.swift
//  XMediaFormatConvert
//
//  Created by andy brooks on 2025/9/7.
//

import Foundation
import UniformTypeIdentifiers

/// 图片文件扫描器
class ImageFileScanner: ObservableObject {
    
    /// 扫描指定目录中的图片文件
    /// - Parameter directoryURL: 要扫描的目录URL
    /// - Returns: 找到的图片文件信息数组
    func scanDirectory(_ directoryURL: URL) async throws -> [ImageFileInfo] {
        let fileManager = FileManager.default
        
        // 检查目录是否存在
        guard fileManager.fileExists(atPath: directoryURL.path) else {
            throw ImageScannerError.directoryNotFound(directoryURL.path)
        }
        
        // 获取目录内容
        let contents = try fileManager.contentsOfDirectory(
            at: directoryURL,
            includingPropertiesForKeys: [.fileSizeKey, .creationDateKey, .contentTypeKey],
            options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants]
        )
        
        var imageFiles: [ImageFileInfo] = []
        
        for url in contents {
            // 检查是否为图片文件
            if let imageInfo = try await createImageFileInfo(from: url) {
                imageFiles.append(imageInfo)
            }
        }
        
        // 按文件名排序
        return imageFiles.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
    
    /// 从URL创建图片文件信息
    private func createImageFileInfo(from url: URL) async throws -> ImageFileInfo? {
        let fileManager = FileManager.default
        
        // 检查文件是否存在
        guard fileManager.fileExists(atPath: url.path) else {
            return nil
        }
        
        // 获取文件属性
        let attributes = try fileManager.attributesOfItem(atPath: url.path)
        let fileSize = attributes[.size] as? Int64 ?? 0
        let creationDate = attributes[.creationDate] as? Date
        
        // 检查文件类型
        let resourceValues = try url.resourceValues(forKeys: [.contentTypeKey])
        let contentType = resourceValues.contentType
        
        // 判断是否为图片文件
        guard let contentType = contentType,
              contentType.conforms(to: .image) else {
            return nil
        }
        
        // 确定图片格式
        let format = determineImageFormat(from: contentType, fileExtension: url.pathExtension)
        
        return ImageFileInfo(
            url: url,
            name: url.lastPathComponent,
            size: fileSize,
            format: format,
            creationDate: creationDate
        )
    }
    
    /// 根据内容类型和文件扩展名确定图片格式
    private func determineImageFormat(from contentType: UTType, fileExtension: String) -> ImageFormat? {
        // 首先尝试从UTI确定格式
        for format in ImageFormat.allCases {
            if contentType.identifier == format.uti {
                return format
            }
        }
        
        // 如果UTI无法确定，尝试从文件扩展名确定
        return ImageFormat.from(fileExtension: fileExtension)
    }
    
    /// 检查文件是否为支持的图片格式
    func isSupportedImageFile(_ url: URL) -> Bool {
        let fileExtension = url.pathExtension.lowercased()
        return ImageFormat.from(fileExtension: fileExtension) != nil
    }
    
    /// 获取支持的图片文件扩展名列表
    var supportedExtensions: [String] {
        return ImageFormat.allCases.map { $0.fileExtension }
    }
}

/// 图片扫描错误类型
enum ImageScannerError: LocalizedError {
    case directoryNotFound(String)
    case permissionDenied(String)
    case invalidDirectory(String)
    
    var errorDescription: String? {
        switch self {
        case .directoryNotFound(let path):
            return "目录不存在: \(path)"
        case .permissionDenied(let path):
            return "没有访问权限: \(path)"
        case .invalidDirectory(let path):
            return "无效的目录: \(path)"
        }
    }
}
