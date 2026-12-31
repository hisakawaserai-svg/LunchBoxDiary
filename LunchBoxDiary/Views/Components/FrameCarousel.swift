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
    let screenWidthPt: CGFloat
    init(image: Binding<UIImage?>, theme: Binding<FrameTheme>, color: Color, title: String, date: Date, screenWidthPt: CGFloat) {
        self._image = image
        self._theme = theme
        self.color = color
        self.title = title
        self.date = date
        self.screenWidthPt = screenWidthPt
        _scrolledTheme = State(initialValue: theme.wrappedValue)
    }
    
    @State private var scrolledTheme: FrameTheme?
    
    var body: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 16) {
                ForEach(FrameTheme.allCases, id: \.self) { t in
                    FrameView(theme: t, color: color, image: $image, title: normalizedString(title), date: date)
                }
            }
            .scrollTargetLayout()
        }
        .frame(height: frameHeight + 24)
        .scrollPosition(id: $scrolledTheme)
        .onChange(of: scrolledTheme) {
            if let scrolledTheme { theme = scrolledTheme }
        }
        .contentMargins(.horizontal, max((screenWidthPt - frameWidth) / 2, 0), for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
    }
}
