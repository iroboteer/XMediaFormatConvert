//
//  ImageConversionViewModel.swift
//  XMediaFormatConvert
//
//  Created by andy brooks on 2025/9/7.
//

import Foundation
import SwiftUI

/// 图片转换视图模型
@MainActor
class ImageConversionViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var selectedFolder: URL?
    @Published var selectedFormat: ImageFormat = .jpg
    @Published var imageFiles: [ImageFileInfo] = []
    @Published var isScanning = false
    @Published var isConverting = false
    @Published var conversionResult: BatchConversionResult?
    @Published var showError = false
    @Published var showResult = false
    @Published var errorMessage: String?
    @Published var quality: Float = 0.9
    
    // MARK: - Private Properties
    private let fileScanner = ImageFileScanner()
    private let imageConverter = ImageConverter()
    
    // MARK: - Computed Properties
    var selectedFolderName: String? {
        selectedFolder?.lastPathComponent
    }
    
    var canStartConversion: Bool {
        !imageFiles.isEmpty && !isConverting && !isScanning
    }
    
    // MARK: - Public Methods
    
    /// 选择文件夹
    func selectFolder() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.prompt = "选择文件夹"
        
        if panel.runModal() == .OK, let url = panel.url {
            selectedFolder = url
            scanFolder(url)
        }
    }
    
    /// 开始转换
    func startConversion() {
        guard let sourceFolder = selectedFolder else { return }
        
        isConverting = true
        conversionResult = nil
        
        Task {
            let outputDirectory = imageConverter.createOutputDirectory(for: sourceFolder)
            print("输出目录: \(outputDirectory.path)")
            
            let result = await imageConverter.convertImages(
                imageFiles,
                to: selectedFormat,
                outputDirectory: outputDirectory,
                quality: quality
            ) { current, total in
                // 更新进度（如果需要的话）
                print("转换进度: \(current)/\(total)")
            }
            
            await MainActor.run {
                self.conversionResult = result
                self.isConverting = false
                self.showResult = true
            }
        }
    }
    
    // MARK: - Private Methods
    
    /// 扫描文件夹
    private func scanFolder(_ url: URL) {
        isScanning = true
        imageFiles = []
        
        Task {
            do {
                let files = try await fileScanner.scanDirectory(url)
                
                await MainActor.run {
                    self.imageFiles = files
                    self.isScanning = false
                }
                
            } catch {
                await MainActor.run {
                    self.isScanning = false
                    self.errorMessage = error.localizedDescription
                    self.showError = true
                }
            }
        }
    }
}
