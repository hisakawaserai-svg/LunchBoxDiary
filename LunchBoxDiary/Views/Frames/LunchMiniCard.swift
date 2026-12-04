//
//  LunchMiniCard.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/02.
//

import SwiftUI

struct LunchMiniCard: View {
    let lunch: LunchBox
    @State private var uiImage: UIImage?
    
    var body: some View {
        MiniCardView(color: Color(hex: lunch.frame.color) ?? .pink, image: uiImage)
            .task(id: lunch.thumbnail) { uiImage = UIImage(data: lunch.thumbnail) }
    }
}
