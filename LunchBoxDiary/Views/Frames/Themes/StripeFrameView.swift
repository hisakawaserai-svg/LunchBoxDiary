//
//  StripeFrameView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/04.
//

import SwiftUI

struct StripeFrameView: View {
    @AppStorage(StorageKey.decorationOpacity) private var decorationOpacity: Double = FrameDefaults.decorationOpacity
    
    let color: Color
    @Binding var image: UIImage?
    let title: String?
    let date: Date
    
    private var paper: Color { FrameTheme.stripe.baseColor(for: color) }
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 24)
                .fill(FrameTheme.stripe.background(for: color))
            PhotoView(image: $image)
            
            // 写真と紙の境目の白い線
            Rectangle()
                .fill(.white)
                .frame(width: 326, height: 4)
                .shadow(color: .black.opacity(0.25), radius: 1, y: 1)
                .offset(y: 174)
                .allowsHitTesting(false)
            
            ZStack(alignment: .topLeading) {
                StripeBand(color: color)
                StripeBand(color: color)
                    .offset(y: frameHeight - 18)
            }
            .frame(width: frameWidth, height: frameHeight, alignment: .topLeading)
            .compositingGroup()
            .opacity(decorationOpacity)
            .clipShape(.rect(cornerRadius: 24))
            .allowsHitTesting(false)
            
            HStack(spacing: 3) {
                Text(title ?? defaultTitle)
                    .font(.custom("HiraginoSans-W3", size: 17))
                    .foregroundColor(paper.textColor)
                    .lineLimit(2)
                    .frame(width: 180, alignment: .leading)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 8)
                Text(date.displayDate(.dot))
                    .font(.custom("SnellRoundhand", size: 15))
                    .opacity(0.9)
                    .foregroundColor(paper.textColor)
                    .fixedSize()
            }
            .frame(width: 266, height: 60)
            .padding(.top, 178)
            .padding(.leading, 30)
        }
        .frame(width: frameWidth, height: frameHeight, alignment: .topLeading)
    }
}

struct StripeBand: View {
    let color: Color
    
    /// 相対輝度を使い、stripeBandで使うcolorに近い色にする
    private var stripeSecondColor: Color {
        color.isLight ? .white : Color(hex: "#3A2E2E") ?? .black
    }
    
    var body: some View {
        Canvas { ctx, size in
            // 下地を塗る
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(color))
            
            ctx.rotate(by: .degrees(45))
            for x in stride(from: 0, to: size.width, by: 22) {
                let rect = CGRect(x: x, y: -size.width, width: 11, height: size.width + size.height)
                ctx.fill(Path(rect), with: .color(stripeSecondColor))
            }
        }
        .frame(height: 18)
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
            context.fill(CGRect(x: 450, y: 0, width: 900, height: 1200))
        }
        let uiImage = UIImage(data: data) ?? UIImage()
        
        return uiImage
    }()
    
    NavigationStack {
        FrameView(theme: .stripe, color: FrameDefaults.color, image: $img, title: "春の彩り弁当 Lunch 2026 - Fresh Bento Box - Daily", date: Date())
    }
}
