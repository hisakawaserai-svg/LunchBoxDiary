//
//  DefaultFrameView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/31.
//

import SwiftUI

struct DefaultFrameView: View {
    @AppStorage(StorageKey.defaultFrameTheme) private var defaultFrameTheme = FrameDefaults.theme
    @AppStorage(StorageKey.defaultFrameColor) private var defaultFrameColor = FrameDefaults.colorHex
    
    @State private var image: UIImage? = UIImage(named: "00_original")
    
    private var color: Binding<Color> {
        Binding(
            get: { Color(hex: defaultFrameColor) ?? FrameDefaults.color },
            set: { defaultFrameColor = $0.hexString }
        )
    }
    
    var body: some View {
        GeometryReader { geo in
            FrameCarousel(image: $image, theme: $defaultFrameTheme, color: FrameDefaults.color, title: defaultTitle, date: Date(), screenWidthPt: geo.size.width)
        }
    }
}
