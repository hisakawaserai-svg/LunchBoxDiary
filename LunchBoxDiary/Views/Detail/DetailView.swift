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
    
    /// 次に移動する記録idを返す
    private func neighborID(of id: UUID?) -> UUID? {
        guard let index = lunchBoxes.firstIndex(where: { $0.id == id }) else { return nil }
        // 同じ日の場合は一つ前を優先する
        if lunchBoxes.indices.contains(index - 1),
            Calendar.app.isDate(lunchBoxes[index - 1].date, inSameDayAs: lunchBoxes[index].date) {
            return lunchBoxes[index - 1].id
        } else if lunchBoxes.indices.contains(index + 1) {
            return lunchBoxes[index + 1].id     // 次の日の記録(index + 1)
        } else if lunchBoxes.indices.contains(index - 1) {
            return lunchBoxes[index - 1].id     // 前の日の記録(index - 1)
        }
        return nil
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
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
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
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button("編集") { editingLunch = currentLunch }
                    Menu {
                        Button("この記録を削除", systemImage: "trash", role: .destructive) {
                            isShowDeleteAlert = true
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                    .accessibilityLabel("その他")
                }
            }
            .fullScreenCover(item: $editingLunch) { lunch in
                CreateView(lunch: lunch)
            }
            .alert("この記録を削除しますか？", isPresented: $isShowDeleteAlert) {
                Button("キャンセル", role: .cancel) {}
                Button("削除", role: .destructive) {
                    guard let currentLunch else { return }
                    let next = neighborID(of: currentID)
                    modelContext.delete(currentLunch)
                    if let next {
                        withAnimation(.smooth(duration: 0.3)) {
                            currentID = next
                        }
                    } else { dismiss() }
                }
            } message: {
                Text("この記録と写真はすべて削除され、復元できません。")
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
