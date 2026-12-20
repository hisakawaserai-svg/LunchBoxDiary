//
//  CameraGuideOverlay.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/20.
//

import SwiftUI

struct CameraGuideOverlay: View {
    var isGuide: Bool
    var isLandscape = false   // 撮る前に、スマホを横に持っているか
    var animated = true

    var body: some View {
        ZStack {
            guide(landscape: false)
                .opacity(isLandscape ? 0 : 1)
            guide(landscape: true)
                .opacity(isLandscape ? 1 : 0)
        }
        .animation(animated ? .smooth : nil, value: isLandscape)
        .allowsHitTesting(false)
    }
        
    private func guide(landscape: Bool) -> some View {
        GeometryReader { geo in
            let ratio = photoHeight / frameWidth
            // 横持ちは、写真の長い辺が、画面の縦に向く。だから帯は、縦長になる
            let size = landscape
            ? CGSize(width: geo.size.height * ratio, height: geo.size.height)
            : CGSize(width: geo.size.width, height: geo.size.width * ratio)
            let band = CGRect(
                x: (geo.size.width - size.width) / 2,
                y: (geo.size.height - size.height) / 2,
                width: size.width,
                height: size.height
            )
            if isGuide {
                // 全体の四角から、帯をくり抜いた形を、暗く塗る
                Path { path in
                    path.addRect(CGRect(origin: .zero, size: geo.size))
                    path.addRect(band)
                }
                .fill(.black.opacity(0.35), style: FillStyle(eoFill: true))
                
                // 帯の「長い辺」だけに、線を引く(画面の端に当たる辺は、引かない)
                Path { path in
                    if landscape {
                        path.move(to: CGPoint(x: band.minX, y: band.minY))
                        path.addLine(to: CGPoint(x: band.minX, y: band.maxY))
                        path.move(to: CGPoint(x: band.maxX, y: band.minY))
                        path.addLine(to: CGPoint(x: band.maxX, y: band.maxY))
                    } else {
                        path.move(to: CGPoint(x: band.minX, y: band.minY))
                        path.addLine(to: CGPoint(x: band.maxX, y: band.minY))
                        path.move(to: CGPoint(x: band.minX, y: band.maxY))
                        path.addLine(to: CGPoint(x: band.maxX, y: band.maxY))
                    }
                }
                .stroke(.white, lineWidth: 1)
            }
        }
    }
}
