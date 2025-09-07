//
//  FileRowView.swift
//  XMediaFormatConvert
//
//  Created by andy brooks on 2025/9/7.
//

import SwiftUI

/// 文件行视图
struct FileRowView: View {
    let file: ImageFileInfo
    
    var body: some View {
        HStack(spacing: 12) {
            // 文件图标
            Image(systemName: iconName)
                .font(.system(size: 16))
                .foregroundColor(.accentColor)
                .frame(width: 20)
            
            // 文件信息
            VStack(alignment: .leading, spacing: 2) {
                Text(file.name)
                    .font(.subheadline)
                    .lineLimit(1)
                
                HStack {
                    if let format = file.format {
                        Text(format.displayName)
                            .font(.caption)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.accentColor.opacity(0.2))
                            .foregroundColor(.accentColor)
                            .cornerRadius(4)
                    }
                    
                    Text(file.formattedSize)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                }
            }
            
            Spacer()
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color.clear)
        .cornerRadius(6)
    }
    
    private var iconName: String {
        guard let format = file.format else { return "doc" }
        
        switch format {
        case .jpg, .png, .bmp, .tiff, .gif, .webp, .heic:
            return "photo"
        }
    }
}

#Preview {
    VStack {
        FileRowView(file: ImageFileInfo(
            url: URL(fileURLWithPath: "/test/image.jpg"),
            name: "sample_image.jpg",
            size: 1024000,
            format: .jpg,
            creationDate: Date()
        ))
        
        FileRowView(file: ImageFileInfo(
            url: URL(fileURLWithPath: "/test/image.png"),
            name: "sample_image.png",
            size: 2048000,
            format: .png,
            creationDate: Date()
        ))
    }
    .padding()
}
