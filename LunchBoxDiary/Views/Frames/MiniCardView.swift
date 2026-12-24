//
//  MiniCardView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/02.
//

import SwiftUI

struct MiniCardView: View {
    let color: Color
    let image: UIImage?
    let theme: FrameTheme
    var label: Int? = nil
    
    var crop: PhotoCrop = PhotoCrop()
    
    var body: some View {
        VStack(spacing: 0) {
            if let label {
                Text("\(label)")
                    .font(.subheadline)
                    .foregroundStyle(theme.baseColor(for: color).textColor)
                    .padding(.top, 3)
            }
            Group {
                if let image {
                    CroppedImage(image: image, crop: crop, width: 44, height: 42)
                } else {
                    Rectangle().fill(Color(hex: "#E3DBD3") ?? .gray)
                }
            }
            .frame(width: 44, height: 42)
            .clipShape(.rect(cornerRadius: 6))
        }
        .frame(width: 52, height: 72, alignment: label == nil ? .center : .top)
        .background(theme.background(for: color, strength: 0.5), in: .rect(cornerRadius: 10))
        .overlay {
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(.black.opacity(0.1), lineWidth: 0.5)
        }
        .shadow(color: .black.opacity(0.12), radius: 1, y: 1)
        .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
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
    
    MiniCardView(color: .white, image: img, theme: .def, label: 12)
    MiniCardView(color: .black, image: img, theme: .def)
}
