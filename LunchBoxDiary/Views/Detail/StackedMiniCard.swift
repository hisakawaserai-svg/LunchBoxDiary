//
//  StackedMiniCard.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/04.
//

import SwiftUI

struct StackedMiniCard: View {
    let lunch: LunchBox
    let count: Int
    let currentID: UUID?
    let distance: Int
    let bell: Double
    
    var body: some View {
        let layers = min(count, 3) - 1
        let color: Color = Color(hex: lunch.frame.color) ?? .pink
        
        ZStack(alignment: .bottomLeading) {
            ForEach((0..<layers).reversed(), id: \.self) { i in
                let step = CGFloat(i + 1) * 3
                RoundedRectangle(cornerRadius: 10)
                    .fill(color.opacity(i == 0 ? 0.55 : 0.3))
                    .frame(width: 52, height: 68)
                    .offset(x: step, y: -step) // 右上にずらす
            }
            
            LunchMiniCard(lunch: lunch)
                .overlay {
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(currentID == lunch.id ? Color.primary : Color.clear, lineWidth: 1.5).padding(-3.5)
                }
                .shadow(color: Color.black.opacity(0.1), radius: 2, y: 1)
        }
        .padding(.top, CGFloat(layers) * 3)
        .padding(.trailing, CGFloat(layers) * 3)
        .scaleEffect(distance == 0 && currentID != lunch.id ? 0.88 : 1.0)
        .scaleEffect(0.6 + 0.4 * bell, anchor: .bottom)
        .compositingGroup()
        .opacity(0.65 + 0.35 * bell)
        .countLabel(count)
    }
}
