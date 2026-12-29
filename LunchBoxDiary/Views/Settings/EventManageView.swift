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
    
    @State private var name: String = ""
    @State private var checkMessage: NameCheckResult?
    @State private var searchName: String = ""
    @FocusState private var isFocused: Bool
    
    private var filteredEvents: [Event] {
        if searchName == "" {
            return events
        }
        return events.filter { $0.name.localizedStandardContains(searchName) }
    }
    
    var body: some View {
        VStack {
            Text("登録したいイベント名を入力してください")
            HStack {
                VStack(alignment: .leading) {
                    TextField("名前", text: $name)
                        .padding()
                        .textFieldStyle(.roundedBorder)
                        .focused($isFocused)
                    Text(checkMessage?.message ?? "")
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.leading)
                }
                Button {
                    let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
                    let check = NameCheckResult.checkName(trimmed, existing: events.map(\.name))
                
                    if check == .ok {
                        modelContext.insert(Event(name: trimmed))
                        isFocused = false
                        name = ""
                        checkMessage = nil
                    } else {
                        checkMessage = (check)
                    }
                } label: {
                    Image(systemName: "plus.circle")
                        .font(.title)
                        .padding()
                }
            }
            Divider()
            
            List {
                ForEach(filteredEvents) { event in
                    let selected = selection?.wrappedValue.contains(event.id) ?? false
                    Button {
                        selection?.wrappedValue.toggle(event.id)
                    } label: {
                        HStack {
                            Text(event.name)
                            Spacer()
                            if selection != nil {
                                Image(systemName: selected ? "checkmark.square" : "square")
                                    .foregroundStyle(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .deleteDisabled(selection != nil)
                }
                .onDelete{ offsets in
                    for index in offsets {
                        modelContext.delete(filteredEvents[index])
                    }
                }
            }
            .searchable(text: $searchName)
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
