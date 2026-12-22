//
//  CroppedImage.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/21.
//

import SwiftUI

/// 写真を、窓(width × height)の中に、cropの位置と倍率で映す
struct CroppedImage: View {
    let image: UIImage
    var crop: PhotoCrop = PhotoCrop()
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        let rect = crop.imageRect(imageSize: image.size, in: CGSize(width: width, height: height))
        Image(uiImage: image)
            .resizable()
            .frame(width: rect.width, height: rect.height)
            .position(x: rect.midX, y: rect.midY)
            .frame(width: width, height: height)
            .clipped()
            .contentShape(.rect)
    }
}
