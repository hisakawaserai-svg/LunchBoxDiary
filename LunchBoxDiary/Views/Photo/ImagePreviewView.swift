//
//  ImagePreviewView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/11/23.
//

import SwiftUI

struct ImagePreviewView: View {
    @Environment(\.canRotatePhoto) private var canRotatePhoto
    @Environment(\.photoCrop) private var photoCrop
    @Environment(\.dismiss) private var dismiss
    @Binding var image: UIImage?
    
    var body: some View {
        VStack {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.opacity(0.7).ignoresSafeArea())
        .transaction { $0.animation = nil }
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { dismiss() } label: { Image(systemName: "xmark") }
            }
            ToolbarItemGroup(placement: .topBarTrailing) {
                if canRotatePhoto {
                    if let image {
                        NavigationLink {
                            PhotoCropEditor(image: image, crop: photoCrop, onDone: { dismiss() })
                        } label: {
                            Image(systemName: "crop")
                                .accessibilityLabel("位置を調整")
                        }
                    }
                    Button {
                        image = image?.rotatedClockwise90()
                        photoCrop.wrappedValue = photoCrop.wrappedValue.rotatedClockwise()
                    } label: {
                        Image(systemName: "rotate.right")
                    }
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var img: UIImage? = {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 900, height: 1200), format: format)
        let data: Data = renderer.jpegData(withCompressionQuality: 1) { context in
            UIColor.gray.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 450, height: 1200))
            UIColor.black.setFill()
            context.fill(CGRect(x: 450, y: 0, width: 450, height: 1200))
        }
        let uiImage = UIImage(data: data) ?? UIImage()
        
        return uiImage
    }()
    
    ImagePreviewView(image: $img)
}
