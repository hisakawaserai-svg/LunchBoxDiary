//
//  PhotoLink.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/11/23.
//

import SwiftUI

struct PhotoLink<Content: View>: View {
    @Namespace private var ns
    @Binding var image: UIImage?
    @ViewBuilder let content: () -> Content
    
    @State private var isShowPreview: Bool = false
    
    var body: some View {
        Button { isShowPreview = true } label: { content() }
        .buttonStyle(.plain)
        .matchedTransitionSource(id: "previewImage", in: ns)
        .fullScreenCover(isPresented: $isShowPreview) {
            NavigationStack {
                ImagePreviewView(image: $image)
            }
            .navigationTransition(.zoom(sourceID: "previewImage", in: ns))
        }
    }
}
