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
        VStack(spacing: 4) {
            GeometryReader{ geo in
                ScrollViewReader { proxy in
                    ScrollView(.horizontal) {
                        LazyHStack(spacing: 16) {
                            ForEach(FrameTheme.allCases, id: \.self) { t in
                                FrameView(theme: t, color: color, image: $image, title: normalizedString(title), date: date)
                            }
                        }
                        .scrollTargetLayout()
                    }
                    // 最初の配置が終わる前だと位置が余白の分だけずれるため、少し待ってから移動する
                    .task {
                        try? await Task.sleep(for: .milliseconds(50))
                        proxy.scrollTo(theme, anchor: .center)
                    }
                    .scrollPosition(id: $scrolledTheme)
                    .onChange(of: scrolledTheme) {
                        if let scrolledTheme { theme = scrolledTheme }
                    }
                    .onChange(of: theme) {
                        if scrolledTheme != theme { withAnimation { scrolledTheme = theme } }
                    }
                    .contentMargins(.horizontal, max((geo.size.width - frameWidth) / 2, 0), for: .scrollContent)
                    .scrollTargetBehavior(.viewAligned)
                    .scrollIndicators(.hidden)
                }
            }
            .frame(height: frameHeight + 24)
            
            PageControl(
                count: FrameTheme.allCases.count,
                 index: Binding(
                    get: { FrameTheme.allCases.firstIndex(of: scrolledTheme ?? theme) ?? 0 },
                    set: { newIndex in withAnimation { scrolledTheme = FrameTheme.allCases[newIndex] } }
                )
            )
        }
    }
}
