//
//  ContentView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/11/11.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    
    @State private var isShowCreate: Bool = false

    var body: some View {
        VStack {
            CalendarView()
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
        .fullScreenCover(isPresented: $isShowCreate) {
            CreateView()
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [LunchBox.self, Event.self, Who.self])
}
