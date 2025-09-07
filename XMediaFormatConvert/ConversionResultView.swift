//
//  ConversionResultView.swift
//  XMediaFormatConvert
//
//  Created by andy brooks on 2025/9/7.
//

import SwiftUI

/// 转换结果视图
struct ConversionResultView: View {
    let result: BatchConversionResult
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            // 标题栏
            HStack {
                Text("转换结果")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Spacer()
                
                Button("完成") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(.horizontal)
            
            ScrollView {
                VStack(spacing: 20) {
                    // 结果概览
                    resultOverviewView
                    
                    // 详细结果列表
                    detailedResultsView
                    
                    // 操作按钮
                    actionButtonsView
                }
                .padding()
            }
        }
        .frame(minWidth: 600, minHeight: 500)
    }
    
    // MARK: - Result Overview View
    private var resultOverviewView: some View {
        VStack(spacing: 16) {
            // 成功图标
            Image(systemName: result.successRate == 1.0 ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                .font(.system(size: 50))
                .foregroundColor(result.successRate == 1.0 ? .green : .orange)
            
            // 统计信息
            VStack(spacing: 8) {
                Text("转换完成")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                HStack(spacing: 20) {
                    StatisticView(
                        title: "总文件",
                        value: "\(result.totalFiles)",
                        color: .primary
                    )
                    
                    StatisticView(
                        title: "成功",
                        value: "\(result.successfulConversions)",
                        color: .green
                    )
                    
                    StatisticView(
                        title: "失败",
                        value: "\(result.failedConversions)",
                        color: .red
                    )
                }
                
                Text("成功率: \(Int(result.successRate * 100))%")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text("处理时间: \(result.formattedProcessingTime)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color.secondary.opacity(0.1))
        .cornerRadius(12)
    }
    
    // MARK: - Detailed Results View
    private var detailedResultsView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("详细结果")
                .font(.headline)
            
            LazyVStack(spacing: 4) {
                ForEach(result.results) { conversionResult in
                    ConversionResultRowView(result: conversionResult)
                }
            }
            .frame(maxHeight: 300)
            .background(Color.secondary.opacity(0.05))
            .cornerRadius(8)
        }
    }
    
    // MARK: - Action Buttons View
    private var actionButtonsView: some View {
        VStack(spacing: 12) {
            Button(action: openOutputFolder) {
                HStack {
                    Image(systemName: "folder")
                    Text("打开输出文件夹")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.accentColor)
                .foregroundColor(.white)
                .cornerRadius(8)
            }
            .buttonStyle(.plain)
            
            Text("输出位置: \(result.outputDirectory.lastPathComponent)")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
    
    // MARK: - Actions
    private func openOutputFolder() {
        NSWorkspace.shared.open(result.outputDirectory)
    }
}

/// 统计信息视图
struct StatisticView: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

/// 转换结果行视图
struct ConversionResultRowView: View {
    let result: ConversionResult
    
    var body: some View {
        HStack(spacing: 12) {
            // 状态图标
            Image(systemName: result.success ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 16))
                .foregroundColor(result.success ? .green : .red)
            
            // 文件信息
            VStack(alignment: .leading, spacing: 2) {
                Text(result.sourceFile.name)
                    .font(.subheadline)
                    .lineLimit(1)
                
                HStack {
                    Text("→ \(result.targetFormat.displayName)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(String(format: "%.2fs", result.processingTime))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color.clear)
        .cornerRadius(6)
    }
}

#Preview {
    ConversionResultView(result: BatchConversionResult(
        totalFiles: 5,
        successfulConversions: 4,
        failedConversions: 1,
        results: [
            ConversionResult(
                sourceFile: ImageFileInfo(
                    url: URL(fileURLWithPath: "/test/image1.jpg"),
                    name: "image1.jpg",
                    size: 1024000,
                    format: .jpg,
                    creationDate: Date()
                ),
                targetFormat: .png,
                success: true,
                outputURL: URL(fileURLWithPath: "/test/image1.png"),
                error: nil,
                processingTime: 0.5
            ),
            ConversionResult(
                sourceFile: ImageFileInfo(
                    url: URL(fileURLWithPath: "/test/image2.jpg"),
                    name: "image2.jpg",
                    size: 2048000,
                    format: .jpg,
                    creationDate: Date()
                ),
                targetFormat: .png,
                success: false,
                outputURL: nil,
                error: NSError(domain: "test", code: 1, userInfo: [NSLocalizedDescriptionKey: "转换失败"]),
                processingTime: 0.3
            )
        ],
        totalProcessingTime: 2.5,
        outputDirectory: URL(fileURLWithPath: "/test/output")
    ))
}
