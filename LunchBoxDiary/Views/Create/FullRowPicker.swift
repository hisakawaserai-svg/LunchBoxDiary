//
//  FullRowPicker.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/19.
//

import SwiftUI

struct FullRowPicker<Picker: View, Content: View>: View {
    @ViewBuilder let picker: Picker      // ColorPicker や DatePicker
    @ViewBuilder let content: Content    // 見た目の行
    @State private var rowSize: CGSize = .zero
    @State private var pickerSize: CGSize = .zero
    
    private var scale: CGSize {
        guard pickerSize.width > 0, pickerSize.height > 0 else {
            return CGSize(width: 1, height: 1)
        }
        return CGSize(
            width: rowSize.width / pickerSize.width,
            height: rowSize.height / pickerSize.height
        )
    }
    
    var body: some View {
        // ColorPicker は色見本の部分しかタップできない(contentShape も効かない)。
        // そこで本物を行全体に拡大して下に置き、見た目の行で覆っている。
        ZStack {
            content
                .background(Color(uiColor: .secondarySystemGroupedBackground))
                .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
                .onGeometryChange(for: CGSize.self) { $0.size } action: { rowSize = $0 }
                .background {
                    picker
                        .labelsHidden()
                        .onGeometryChange(for: CGSize.self) { $0.size } action: { pickerSize = $0 }
                        .scaleEffect(x: scale.width, y: scale.height)
                }
        }
    }
}
