//
//  PageDots.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/31.
//

import SwiftUI

struct PageDots: View {
    let count: Int
    let index: Int
    private let visible = 5

    var body: some View {
        let shown = min(count, visible)
        let leading = min(max(index - shown / 2, 0), count - shown)   // 窓の左端
        HStack(spacing: 4) {
            ForEach(leading..<(leading + shown), id: \.self) { i in
                let isEnd = (i == 0 || i == count - 1) && count > visible
                let dis = abs(index - i)
                let size: CGFloat = (dis == 0 || isEnd) ? 8 : dis == 1 ? 6 : 4
                let color: Color = dis == 0 ? .primary : dis == 1 ? .secondary : Color.secondary.opacity(0.3)
                
                Circle()
                    .foregroundStyle(color)
                    .frame(width: size, height: size)
            }
        }
        .animation(.easeOut ,value: index)
    }
}

#Preview {
    @Previewable @State var index = 0
    let count: Int = 10
    
    VStack(spacing: 24) {
        PageDots(count: count, index: index)
        Stepper("index: \(index)", value: $index, in: 0...(count - 1))
            .padding()
    }
}
