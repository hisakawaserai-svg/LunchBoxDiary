//
//  DetailView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/01.
//

import SwiftUI
import SwiftData

struct DetailView: View {
    @Environment(\.dismiss) private var dismiss
    
    let lunchBoxes: [LunchBox]
    @State private var currentID: UUID?
    
    init(lunches: [LunchBox], startID: UUID) {
        self.lunchBoxes = lunches
        _currentID = State(initialValue: startID)
    }
    
    @State private var editingLunch: LunchBox?
    private var currentLunch: LunchBox? {
        lunchBoxes.first { $0.id == currentID }
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                ScrollView(.horizontal) {
                    LazyHStack(spacing: 0) {
                        ForEach(lunchBoxes) { lunch in
                            DetailPageView(lunch: lunch)
                                .containerRelativeFrame(.horizontal)
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.paging)
                .scrollPosition(id: $currentID)
            }
            .navigationTitle(currentLunch?.date.monthDayWeekday ?? "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("編集") {
                        editingLunch = currentLunch
                    }
                }
            }
            .fullScreenCover(item: $editingLunch) { lunch in
                CreateView(lunch: lunch)
            }
        }
        .environment(\.canRotatePhoto, false)
    }
}

#Preview {
    let container = try! ModelContainer(for: LunchBox.self, Event.self, Who.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let samples = ["ハンバーグ弁当", "からあげ弁当"].map {
        LunchBox(title: $0, image: Data(), thumbnail: Data(), date: Date(), memo: nil,
                 events: nil, who: nil, frame: Frame(theme: .def, color: "#F2A7B9"))
    }
    DetailView(lunches: samples, startID: samples[1].id)
        .modelContainer(container)
}
