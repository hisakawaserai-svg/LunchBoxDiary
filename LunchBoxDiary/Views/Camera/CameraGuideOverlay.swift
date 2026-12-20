//
//  CameraGuideOverlay.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/20.
//

import SwiftUI

struct CameraGuideOverlay: View {
    var isLandscape = false   // 撮る前に、スマホを横に持っているか

    var body: some View {
        GeometryReader { geo in
            let ratio = photoHeight / frameWidth
            // 横持ちは、写真の長い辺が、画面の縦に向く。だから帯は、縦長になる
            let size = isLandscape
                ? CGSize(width: geo.size.height * ratio, height: geo.size.height)
                : CGSize(width: geo.size.width, height: geo.size.width * ratio)
            Rectangle()
                .stroke(.white, lineWidth: 2)
                .frame(width: size.width, height: size.height)
                .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
        .allowsHitTesting(false)
    }
}
