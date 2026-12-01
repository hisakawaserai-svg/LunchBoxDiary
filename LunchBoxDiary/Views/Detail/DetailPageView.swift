//
//  DetailPageView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/01.
//

import SwiftUI

struct DetailPageView: View {
    let lunch: LunchBox
    @State private var uiImage: UIImage?
    
    var body: some View {
        VStack {
            FrameView(theme: lunch.frame.theme, color: Color(hex: lunch.frame.color) ?? .pink, image: $uiImage, title: lunch.title, date: lunch.date)
        }
        .task(id: lunch.image) { uiImage = UIImage(data: lunch.image) }
    }
    
}
