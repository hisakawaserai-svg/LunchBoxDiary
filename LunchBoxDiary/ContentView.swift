//
//  ContentView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/11/11.
//

import SwiftUI
import StoreKit
import SwiftData

struct ContentView: View {
    @AppStorage(StorageKey.savedCount) private var savedCount = 0
    @Environment(\.modelContext) private var modelContext
    @Environment(\.requestReview) private var requestReview
    
    @State private var isShowCreate: Bool = false

    var body: some View {
        VStack {
            HomeView()
        }
        .overlay(alignment: .bottomTrailing) {
            Button {
                isShowCreate.toggle()
            } label: {
                Image(systemName: "plus")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(Color.accentColor, in: .circle)
            }
            .shadow(color: .black.opacity(0.12), radius: 1, y: 1)
            .padding()
            .accessibilityLabel("記録を作成")
        }
        .frame(maxWidth: .infinity)
        .onChange(of: savedCount) {
            if ReviewPrompt.isMilestone(savedCount) {
                requestReview()
            }
        }
        .fullScreenCover(isPresented: $isShowCreate) {
            CreateView()
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [LunchBox.self, Event.self, Who.self])
}
