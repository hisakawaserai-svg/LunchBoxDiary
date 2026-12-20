//
//  PhotoView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/11/26.
//

import SwiftUI

struct PhotoView: View {
    @Binding var image: UIImage?
    
    @Environment(\.addPhotoAction) private var addPhotoAction
    @Environment(\.photoIssue) private var photoIssue
    
    var width: CGFloat = frameWidth
    var height: CGFloat = photoHeight
    var radius: RectangleCornerRadii = .init(topLeading: 24, topTrailing: 24)
    
    var body: some View {
        if let image {
            PhotoLink(image: $image) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: width, height: height, alignment: .center)
                    .clipShape(.rect(cornerRadii: radius))
            }
        } else {
            if let addPhotoAction {
                Button { addPhotoAction() } label: {
                    ZStack {
                        Rectangle().fill(Color(hex: "#E3DBD3") ?? .gray)
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(Color(hex: "#4A3F36") ?? .primary,
                                          style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                            .padding(14)
                        VStack(spacing: 6) {
                            Image(systemName: "camera").font(.system(size: 36))
                            Text("写真を追加").font(.headline)
                            if let photoIssue {
                                Label(photoIssue.message, systemImage: "photo.badge.exclamationmark")
                                    .font(.footnote)
                                    .foregroundStyle(Color(hex: "#B3261E") ?? .red) 
                            } else {
                                Text("撮影 または アルバムから選ぶ").font(.footnote)
                            }
                        }
                        .foregroundStyle(Color(hex: "#4A3F36") ?? .primary)
                    }
                    .frame(width: width, height: height)
                    .clipShape(.rect(cornerRadii: radius))
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
            } else {
                Rectangle().fill(Color(hex: "#E3DBD3") ?? .gray)
                    .frame(width: width, height: height, alignment: .topLeading)
                    .clipShape(.rect(cornerRadii: radius))
            }
        }
    }
}
