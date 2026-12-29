//
//  EventManageView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/11/18.
//

import SwiftUI
import SwiftData

struct EventManageView: View {
    let selection: Binding<Set<UUID>>?
    init(selection: Binding<Set<UUID>>? = nil) { self.selection = selection }
    
    @Query(sort: \Event.name) private var events: [Event]
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismissSearch) private var dismissSearch
    
    @State private var searchName: String = ""
    
    private var filteredEvents: [Event] {
        if searchName == "" {
            return events
        }
        return events.filter { $0.name.localizedStandardContains(searchName) }
    }
    private var trimmedName: String {
        searchName.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    private var nameCheck: NameCheckResult {
        NameCheckResult.checkName(trimmedName, existing: events.map(\.name))
    }
    
    private func addEvent() {
        let event = Event(name: trimmedName)
        modelContext.insert(event)
        if selection != nil { selection?.wrappedValue.insert(event.id) }
        searchName = ""
        dismissSearch()
    }
    
    var body: some View {
        VStack {
            if !searchName.isEmpty {
                CharCountRow(count: validChar(trimmedName), maxLength: nameMaxLength, errorMessage: nameCheck == .tooLong ? NameCheckResult.tooLong.message : nil)
                    .padding(.horizontal)
            }
            List {
                if searchName == "" {
                    VStack {
                        Image(systemName: "flag")
                            .font(.title2)
                            .foregroundStyle(Color.accentColor)
                            .frame(width: 56, height: 56)
                            .background(Color.accentColor.opacity(0.12), in: .circle)
                            .accessibilityHidden(true)
                        
                        Text("お弁当の日の出来事を登録します。\n(例: 運動会、遠足)")
                            .font(.footnote)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal)
                    }
                    .frame(maxWidth: .infinity)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
                
                Section {
                    ForEach(filteredEvents) { event in
                        let isOn = selection?.wrappedValue.contains(event.id) ?? false
                        Button {
                            selection?.wrappedValue.toggle(event.id)
                        } label: {
                            HStack {
                                Text(event.name)
                                Spacer()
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
                        .deleteDisabled(selection != nil)
                    }
                    .onDelete{ offsets in
                        for index in offsets {
                            modelContext.delete(filteredEvents[index])
                        }
                    }
                } header: {
                    HStack {
                        Text(searchName.isEmpty ? "登録済み(\(filteredEvents.count)件)" : " 該当(\(filteredEvents.count)件)")
                        Spacer()
                        if let selection {
                            Text(selection.wrappedValue.isEmpty ? "選択なし" : "\(selection.wrappedValue.count)件選択中")
                        }
                    }
                }
                
                if nameCheck == .ok {
                    Section {
                        Button { addEvent() } label: {
                            Label("「\(trimmedName)」を新規追加", systemImage: "plus.circle.fill")
                        }
                    }
                } else if nameCheck == .duplicate {
                    Section {
                        Text("すでに存在する名前です")
                            .foregroundStyle(.red)
                    }
                }
            }
            .searchable(
                text: $searchName,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "検索、または新しい名前を入力"
            )
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
        }
        .navigationTitle("イベント")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(.systemGroupedBackground), ignoresSafeAreaEdges: .vertical)
        .animation(.easeInOut(duration: 0.1), value: searchName)
    }
}

#Preview {
    NavigationStack {
        EventManageView()
            .modelContainer(for: [LunchBox.self, Event.self, Who.self])
    }
}
