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
    @Environment(\.modelContext) private var modelContext
    
    let lunchBoxes: [LunchBox]
    private let days: [LunchDay]
    private let dayIndexByID: [UUID: Int]
    init(lunches: [LunchBox], startID: UUID) {
        self.days = lunches.getLunchDays()
        self.lunchBoxes = days.flatMap(\.lunches)
        self.dayIndexByID = Dictionary(
            uniqueKeysWithValues: days.enumerated().flatMap { index, day in
                day.lunches.map { ($0.id, index) }
            }
        )
        _currentID = State(initialValue: startID)
    }
    @State private var currentID: UUID?
    @State private var isShowDeleteAlert = false
    @State private var editingLunch: LunchBox?
    
    private var currentLunch: LunchBox? {
        lunchBoxes.first { $0.id == currentID }
    }
    private var currentIndex: Int {
        guard let currentID else { return 0 }
        return dayIndexByID[currentID] ?? 0
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                ScrollView(.horizontal) {
                    LazyHStack(spacing: 0) {
                        ForEach(lunchBoxes) { lunch in
                            DetailPageView(lunch: lunch)
                                .containerRelativeFrame(.horizontal)
                                .environment(\.photoCrop, .constant(lunch.crop))
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.paging)
                .scrollPosition(id: $currentID)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                DayStripView(days: days, currentIndex: currentIndex, dayIndexByID: dayIndexByID, currentID: $currentID)
                    .padding(.vertical, 8)
                    .background(.bar)
            }
            .navigationTitle(currentLunch?.date.monthDayWeekday ?? "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                        .accessibilityLabel("閉じる")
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
