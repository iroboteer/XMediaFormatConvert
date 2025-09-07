//
//  ContentView.swift
//  XMediaFormatConvert
//
//  Created by andy brooks on 2025/9/7.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ImageConversionViewModel()
    
    var body: some View {
        NavigationSplitView {
            VStack(spacing: 20) {
                // 标题区域
                headerView
                
                // 文件夹选择区域
                folderSelectionView
                
                // 格式选择区域
                formatSelectionView
                
                // 文件列表区域
                fileListView
                
                Spacer()
                
                // 转换控制区域
                conversionControlView
            }
            .padding()
            .navigationTitle("图片格式转换")
        } detail: {
            if let result = viewModel.conversionResult {
                ConversionResultView(result: result)
            } else {
                VStack {
                    Image(systemName: "photo.on.rectangle.angled")
                        .font(.system(size: 60))
                        .foregroundColor(.secondary)
                    Text("选择文件夹开始转换")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .alert("错误", isPresented: $viewModel.showError) {
            Button("确定") { }
        } message: {
            Text(viewModel.errorMessage ?? "未知错误")
        }
        .sheet(isPresented: $viewModel.showResult) {
            if let result = viewModel.conversionResult {
                ConversionResultView(result: result)
            }
        }
    }
    
    // MARK: - Header View
    private var headerView: some View {
        VStack(spacing: 8) {
            Image(systemName: "photo.stack")
                .font(.system(size: 40))
                .foregroundColor(.accentColor)
            
            Text("批量图片格式转换工具")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("支持 JPG、PNG、BMP、TIFF、GIF、WebP、HEIC 格式")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
    
    // MARK: - Folder Selection View
    private var folderSelectionView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("选择源文件夹")
                .font(.headline)
            
            HStack {
                Button(action: viewModel.selectFolder) {
                    HStack {
                        Image(systemName: "folder")
                        Text(viewModel.selectedFolderName ?? "点击选择文件夹")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor.opacity(0.1))
                    .foregroundColor(.accentColor)
                    .cornerRadius(8)
                }
                .buttonStyle(.plain)
                
                if viewModel.isScanning {
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }
        }
    }
    
    // MARK: - Format Selection View
    private var formatSelectionView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("选择目标格式")
                .font(.headline)
            
            Picker("目标格式", selection: $viewModel.selectedFormat) {
                ForEach(ImageFormat.allCases) { format in
                    Text(format.displayName)
                        .tag(format)
                }
            }
            .pickerStyle(.segmented)
            .disabled(viewModel.isConverting)
        }
    }
    
    // MARK: - File List View
    private var fileListView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("图片文件列表")
                    .font(.headline)
                
                Spacer()
                
                if !viewModel.imageFiles.isEmpty {
                    Text("\(viewModel.imageFiles.count) 个文件")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            if viewModel.imageFiles.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "photo")
                        .font(.system(size: 30))
                        .foregroundColor(.secondary)
                    
                    Text(viewModel.selectedFolder == nil ? "请先选择文件夹" : "未找到图片文件")
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 100)
                .background(Color.secondary.opacity(0.1))
                .cornerRadius(8)
            } else {
                ScrollView {
                    LazyVStack(spacing: 4) {
                        ForEach(viewModel.imageFiles) { file in
                            FileRowView(file: file)
                        }
                    }
                }
                .frame(maxHeight: 200)
                .background(Color.secondary.opacity(0.05))
                .cornerRadius(8)
            }
        }
    }
    
    // MARK: - Conversion Control View
    private var conversionControlView: some View {
        VStack(spacing: 12) {
            // 质量设置（仅JPEG）
            if viewModel.selectedFormat == .jpg {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("压缩质量")
                            .font(.subheadline)
                        Spacer()
                        Text("\(Int(viewModel.quality * 100))%")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Slider(value: $viewModel.quality, in: 0.1...1.0, step: 0.1)
                        .disabled(viewModel.isConverting)
                }
            }
            
            // 转换按钮
            Button(action: viewModel.startConversion) {
                HStack {
                    if viewModel.isConverting {
                        ProgressView()
                            .scaleEffect(0.8)
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Image(systemName: "arrow.triangle.2.circlepath")
                    }
                    
                    Text(viewModel.isConverting ? "转换中..." : "开始转换")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(viewModel.canStartConversion ? Color.accentColor : Color.secondary)
                .foregroundColor(.white)
                .cornerRadius(8)
            }
            .disabled(!viewModel.canStartConversion)
            .buttonStyle(.plain)
        }
    }
}

#Preview {
    ContentView()
}
