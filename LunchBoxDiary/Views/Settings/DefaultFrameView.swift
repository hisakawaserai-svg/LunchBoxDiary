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
        VStack(spacing: 8) {
            FrameCarousel(image: $image, theme: $defaultFrameTheme, color: FrameDefaults.color, title: defaultTitle, date: Date())
            PageDots(count: FrameTheme.allCases.count,
                     index: FrameTheme.allCases.firstIndex(of: defaultFrameTheme) ?? 0)
                .accessibilityHidden(true)
            Text(defaultFrameTheme.displayName).font(.headline.weight(.semibold))
            Text(defaultFrameTheme.summary)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .navigationTitle("フレーム")
        .frame(maxHeight: .infinity, alignment: .top)
        .background {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
        }
    }
}
