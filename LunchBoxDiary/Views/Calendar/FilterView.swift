//
//  FilterView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/09.
//

import SwiftUI
import SwiftData

struct FilterView: View {
    @Binding var selectedWhoID: UUID?
    @Binding var selectedEventIDs: Set<UUID>
    
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Who.name) private var whos: [Who]
    @Query(sort: \Event.name) private var events: [Event]
    
    @State private var searchName: String = ""
    
    private var filteredWhos: [Who] {
        guard let keyword = normalizedString(searchName) else { return whos }
        return whos.filter { $0.name.localizedStandardContains(keyword) }
    }
    private var filteredEvents: [Event] {
        guard let keyword = normalizedString(searchName) else { return events }
        return events.filter { $0.name.localizedStandardContains(keyword) }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                List {
                    Section("誰に") {
                        ForEach(filteredWhos) { who in
                            Button {
                                if selectedWhoID == who.id {
                                    selectedWhoID = nil
                                } else {
                                    selectedWhoID = who.id
                                }
                            } label: {
                                HStack(spacing: 0) {
                                    Text(who.name)
                                    Spacer()
                                    if selectedWhoID == who.id {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.blue)
                                    }
                                }
                                .contentShape(.rect)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    Section("イベント") {
                        ForEach(filteredEvents) { event in
                            let isSelectEvent = selectedEventIDs.contains(event.id)
                            Button {
                                if isSelectEvent {
                                    selectedEventIDs.remove(event.id)
                                } else {
                                    selectedEventIDs.insert(event.id)
                                }
                            } label: {
                                HStack(spacing: 0) {
                                    Text(event.name)
                                    Spacer()
                                    if isSelectEvent {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.blue)
                                    }
                                }
                                .contentShape(.rect)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .searchable(
                text: $searchName,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "タイトルを検索"
            )
            .navigationTitle("絞り込み")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("リセット") {
                        selectedWhoID = nil
                        selectedEventIDs = []
                    }
                    .disabled(selectedWhoID == nil && selectedEventIDs.isEmpty)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { dismiss() } label: { Text("完了") }
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var selectedWhoID: UUID? = nil
    @Previewable @State var selectedEventIDs: Set<UUID> = []
    FilterView(selectedWhoID: $selectedWhoID, selectedEventIDs: $selectedEventIDs)
}
