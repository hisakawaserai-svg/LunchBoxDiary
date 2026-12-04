//
//  View+App.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/04.
//

import SwiftUI

/// contentの右下に枚数のラベルを重ねて表示
struct CountLabel: ViewModifier {
    let count: Int
    
    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottomTrailing) {
                if (count > 1) {
                    Text("×\(count)")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(Color(.darkGray))
                        .padding(.horizontal, 4)
                        .frame(height: 13)
                        .background(Color.white.opacity(0.95), in: .capsule)
                        .padding(3)
                }
            }
    }
}

extension View {
    /// LunchMiniCard(ミニフレーム)の右下に枚数のラベルを重ねて表示
    func countLabel(_ count: Int) -> some View {
        modifier(CountLabel(count: count))
    }
}
