//
//  CompactPreview.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/19.
//

import SwiftUI

struct CompactPreview: View {
    let color: Color
    let image: UIImage?
    let title: String?
    let date: Date
    let theme: FrameTheme
    
    var crop: PhotoCrop = PhotoCrop()
    private var bgColor: Color { theme.baseColor(for: color) }

    var body: some View {
        HStack(spacing: 12) {
            // 左：サムネイル
            Group {
                if let image {
                    CroppedImage(image: image, crop: crop, width: 56, height: 56)
                } else {
                    ZStack {
                        Rectangle().fill(Color(hex: "#E3DBD3") ?? .gray)
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(Color(hex: "#4A3F36") ?? .primary,
                                          style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                            .padding(4)
                        Image(systemName: "camera")
                            .font(.title2)
                            .foregroundStyle(Color(hex: "#4A3F36") ?? .primary)
                    }
                }
            }
            .frame(width: 56, height: 56)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            
            // 右：タイトルと日付
            VStack(alignment: .leading, spacing: 2) {
                Text(date.displayDate(.dot))
                    .font(.caption)
                Text(title ?? defaultTitle)
                    .font(.headline)
                    .lineLimit(1)
            }
            .foregroundStyle(bgColor.textColor)
            Spacer(minLength: 0)
        }
        .padding(8)
        .background(theme.background(for: color, strength: 0.5), in: RoundedRectangle(cornerRadius: 20))
    }
}
