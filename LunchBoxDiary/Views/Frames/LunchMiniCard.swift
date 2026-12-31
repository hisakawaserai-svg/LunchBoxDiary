//
//  LunchMiniCard.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/02.
//

import SwiftUI

struct LunchMiniCard: View {
    let lunch: LunchBox
    let label: Int?
    @State private var uiImage: UIImage?
    
    init(lunch: LunchBox, label: Int? = nil) {
        self.lunch = lunch
        self.label = label
    }
    
    var body: some View {
        MiniCardView(
            color: Color(hex: lunch.frame.color) ?? FrameDefaults.color,
            image: uiImage,
            theme: lunch.frame.theme,
            label: label,
            crop: lunch.crop
        )
        .task(id: lunch.thumbnail) { uiImage = UIImage(data: lunch.thumbnail) }
    }
}
