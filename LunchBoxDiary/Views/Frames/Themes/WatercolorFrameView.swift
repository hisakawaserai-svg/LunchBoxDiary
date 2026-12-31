//
//  WatercolorFrameView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/11/27.
//

import SwiftUI

struct WatercolorFrameView: View {
    @AppStorage(StorageKey.decorationOpacity) private var decorationOpacity: Double = FrameDefaults.decorationOpacity

    let color: Color
    @Binding var image: UIImage?
    let title: String?
    let date: Date
    
    private var light: Color { FrameTheme.watercolor.baseColor(for: color) }
    private let dots: [Dot] = [
        Dot(x: 16, y: 20, radius: 36, colorType: .main),
        Dot(x: 70, y: -2, radius: 22, colorType: .plus),
        Dot(x: 308, y: 20, radius: 32, colorType: .minus),
        Dot(x: 330, y: 60, radius: 22, colorType: .main),
        Dot(x: 316, y: 238, radius: 38, colorType: .plus),
        Dot(x: 268, y: 264, radius: 26, colorType: .minus),
        Dot(x: 18, y: 234, radius: 32, colorType: .minus),
        Dot(x: -2, y: 120, radius: 24, colorType: .plus),
        Dot(x: 190, y: 270, radius: 24, colorType: .main),
        Dot(x: 154, y: -4, radius: 16, colorType: .minus),
        Dot(x: 330, y: 130, radius: 22, colorType: .main),
        Dot(x: 126, y: 268, radius: 18, colorType: .plus),
    ]
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 24)
                .fill(FrameTheme.watercolor.background(for: color))
            PhotoView(image: $image)
            Rectangle()
                .fill(.white)
                .frame(width: frameWidth, height: 3)
                .shadow(color: .black.opacity(0.25), radius: 1, y: 1)
                .offset(y: 174.5)
                .allowsHitTesting(false)
            
            // にじんだ丸を12個表示
            ZStack(alignment: .topLeading) {
                ForEach(dots) { dot in
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: dot.colorType.colors(from: light),
                                center: UnitPoint(x: 0.4, y: 0.35),
                                startRadius: 0,
                                endRadius: dot.radius * 1.4
                            )
                        )
                        .frame(width: dot.radius * 2, height: dot.radius * 2)
                        .position(x: dot.x, y: dot.y)
                        .hueRotation(.degrees(dot.colorType == .main ? 0 : dot.colorType == .plus ? 38 : -38))
                }
            }
            .frame(width: frameWidth, height: frameHeight)
            .clipShape(.rect(cornerRadius: 24))
            .compositingGroup()
            .opacity(decorationOpacity)
            .allowsHitTesting(false)
            
            VStack(spacing: 0) {
                Text(title ?? defaultTitle)
                    .font(.custom("HiraMaruProN-W4", size: 19))
                    .foregroundColor(light.textColor)
                    .lineLimit(2, reservesSpace: true)
                    .frame(width: 240)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.8)
                Text(date.displayDate(.dot))
                    .font(.custom("SnellRoundhand", size: 16))
                    .foregroundColor(light.textColor)
            }
            .padding(.top, 185)
            .frame(width: frameWidth)
        }
        .frame(width: frameWidth, height: frameHeight, alignment: .topLeading)
    }
}

private enum ColorType {
    case main, plus, minus
    
    func colors(from base: Color) -> [Color] {
        switch self {
        case .main: return [
            base.shade(saturation: 0.22, brightness: 0.92),
            base.shade(saturation: 0.38, brightness: 0.87)
        ]
        case .plus, .minus: return [
            base.shade(saturation: 0.19, brightness: 0.93),
            base.shade(saturation: 0.35, brightness: 0.87)
        ]
        }
    }
}

private struct Dot: Identifiable {
    let id = UUID()
    let x: CGFloat
    let y: CGFloat
    let radius: CGFloat
    let colorType: ColorType
}

#Preview {
    @Previewable @State var img: UIImage? = nil
    WatercolorFrameView(color: FrameDefaults.color, image: $img, title: "春の彩り弁当 Lunch 2026 - Fresh Bento Box - Daily", date: Date())
}
