//
//  CameraGuideOverlay.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/20.
//

import SwiftUI

struct CameraGuideOverlay: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = w * photoHeight / frameWidth   // 画面上の高さ
            Rectangle()
                .stroke(.white, lineWidth: 2)
                .frame(width: w, height: h)
                .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
        .allowsHitTesting(false)
    }
}
