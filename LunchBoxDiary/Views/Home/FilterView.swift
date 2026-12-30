//
//  FilterView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/09.
//

import SwiftUI
import SwiftData

struct FilterView: View {
    @Binding var filter: FilterState
    let lunches: [LunchBox]
    
    @Environment(\.dismiss) private var dismiss
    @Query private var whos: [Who]
    @Query private var events: [Event]
    
    @State private var searchName: String = ""
    
    private var filteredWhos: [Who] {
        let sorted = whos.sortedByName()
        guard let keyword = normalizedString(searchName) else { return sorted }
        return sorted.filter { $0.name.localizedStandardContains(keyword) }
    }
    private var filteredEvents: [Event] {
        let sorted = events.sortedByName()
        guard let keyword = normalizedString(searchName) else { return sorted }
        return sorted.filter { $0.name.localizedStandardContains(keyword) }
    }
    // イベントを含む記録の件数
    private var eventCounts: [UUID: Int] {
        var counts: [UUID: Int] = [:]
        for lunch in lunches {
            for event in lunch.events ?? [] {
                counts[event.id, default: 0] += 1
            }
        }
        return counts
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                List {
                    Section("誰に(1人だけ・横にスクロール)") {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                Chip(title: "指定なし", isOn: filter.whoID == nil) {
                                    filter.whoID = nil
                                }
                                ForEach(filteredWhos) { who in
                                    let isOn = filter.whoID == who.id
                                    Chip(title: who.name, isOn: isOn) {
                                        filter.whoID = isOn ? nil : who.id
                                    }
                                }
                            }
                        }
                    }
                    Section("イベント(複数選択)") {
                        let count = eventCounts
                        ForEach(filteredEvents) { event in
                            let isOn = filter.eventIDs.contains(event.id)
                            Button {
                                filter.eventIDs.toggle(event.id)
                            } label: {
                                HStack(spacing: 12) {
                                    Text(event.name)
                                        .lineLimit(1)
                                    Spacer()
                                    Text("\(count[event.id] ?? 0)")
                                        .foregroundStyle(.secondary)
                                        .monospacedDigit()
                                    Image(systemName: "checkmark")
                                        .opacity(isOn ? 1 : 0)
                                        .foregroundStyle(Color.accentColor)
                                        .frame(width: 18)
                                        .accessibilityHidden(true)
                                }
                                .contentShape(.rect)
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(isOn ? .isSelected : [])
                        }
                    }
                }
            }
            .searchable(
                text: $searchName,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "名前で探す"
            )
            .navigationTitle("絞り込み")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("リセット") {
                        filter = FilterState()
                    }
                    .disabled(!filter.isActive)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { dismiss() } label: { Text("完了") }
                }
            }
        }
    }
}

/// 絞り込み用の選択チップ。
private struct Chip: View {
    let title: String
    let isOn: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if isOn { Image(systemName: "checkmark") }
                Text(title)
                    .lineLimit(1)
            }
            .font(.subheadline)
            .padding(.horizontal, 16)
            .frame(minHeight: 44)
            .background(isOn ? Color.accentColor.opacity(0.12) : Color.clear, in: Capsule())
            .overlay(Capsule().stroke(isOn ? Color.accentColor : Color(.separator), lineWidth: 1))
            .foregroundStyle(isOn ? Color.accentColor : Color.primary)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

#Preview {
    @Previewable @State var filter = FilterState()
    @Previewable @State var lunches: [LunchBox] = []
    FilterView(filter: $filter, lunches: lunches)
}
