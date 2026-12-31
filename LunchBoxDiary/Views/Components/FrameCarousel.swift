//
//  FrameCarousel.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/31.
//

import SwiftUI

struct FrameCarousel: View {
    @Binding var image: UIImage?
    @Binding var theme: FrameTheme
    let color: Color
    let title: String
    let date: Date
    init(image: Binding<UIImage?>, theme: Binding<FrameTheme>, color: Color, title: String, date: Date) {
        self._image = image
        self._theme = theme
        self.color = color
        self.title = title
        self.date = date
        _scrolledTheme = State(initialValue: theme.wrappedValue)
    }
    
    @State private var scrolledTheme: FrameTheme?
    
    var body: some View {
        GeometryReader{ geo in
            ScrollView(.horizontal) {
                LazyHStack(spacing: 16) {
                    ForEach(FrameTheme.allCases, id: \.self) { t in
                        FrameView(theme: t, color: color, image: $image, title: normalizedString(title), date: date)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollPosition(id: $scrolledTheme)
            .onChange(of: scrolledTheme) {
                if let scrolledTheme { theme = scrolledTheme }
            }
            .contentMargins(.horizontal, max((geo.size.width - frameWidth) / 2, 0), for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
        }
        .frame(height: frameHeight + 24)
    }
}
