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
    
    @Query private var events: [Event]
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismissSearch) private var dismissSearch
    
    @State private var searchName: String = ""
    @State private var deleteTarget: Event?
    @State private var isShowDeleteAlert: Bool = false
    @State private var editTarget: Event?
    
    private var filteredEvents: [Event] {
        let sorted = events.sortedByName()
        if trimmedName == "" { return sorted }
        return sorted.filter { $0.name.localizedStandardContains(trimmedName) }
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
            if !trimmedName.isEmpty {
                CharCountRow(count: validChar(trimmedName), maxLength: nameMaxLength, errorMessage: nameCheck == .tooLong ? NameCheckResult.tooLong.message : nil)
                    .padding(.horizontal)
            }
            List {
                if trimmedName == "" {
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
                
                if nameCheck == .ok {
                    Section {
                        Button { addEvent() } label: {
                            Label("「\(trimmedName)」を新規追加", systemImage: "plus.circle.fill")
                        }
                    }
                } else if nameCheck == .duplicate {
                    Section {
                        Label("すでに存在する名前です", systemImage: "exclamationmark.circle")
                            .foregroundStyle(.red)
                    }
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
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button {
                                deleteTarget = event
                                isShowDeleteAlert = true
                            } label: {
                                Label("削除", systemImage: "trash")
                            }
                            .tint(.red)
                            
                            Button { editTarget = event } label: {
                                Label("編集", systemImage: "pencil")
                            }
                        }
                        .contextMenu {
                            Button { editTarget = event } label: {
                                Label("編集", systemImage: "pencil")
                            }
                            
                            Button(role: .destructive) {
                                deleteTarget = event
                                isShowDeleteAlert = true
                            } label: {
                                Label("削除", systemImage: "trash")
                            }
                        }
                    }
                } header: {
                    HStack {
                        Text(trimmedName.isEmpty ? "登録済み(\(filteredEvents.count)件)" : "検索結果(\(filteredEvents.count)件)")
                        Spacer()
                        if let selection {
                            Text(selection.wrappedValue.isEmpty ? "選択なし" : "\(selection.wrappedValue.count)件選択中")
                        }
                    }
                }
            }
            .searchable(
                text: $searchName,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "名前を検索・追加"
            )
            .searchPresentationToolbarBehavior(.avoidHidingContent)
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .alert("「\(deleteTarget?.name ?? "")」を削除しますか？", isPresented: $isShowDeleteAlert) {
                Button("キャンセル", role: .cancel) { deleteTarget = nil }
                Button("削除", role: .destructive) {
                    if let deleteTarget {
                        let targetID = deleteTarget.id
                        let descriptor = FetchDescriptor<LunchBox>(
                            predicate: #Predicate { lunch in
                                lunch.events.flatMap { $0.contains(where: { $0.id == targetID }) } == true
                            }
                        )
                        
                        do {
                            let lunches = try modelContext.fetch(descriptor)
                            for lunch in lunches {
                                lunch.events?.removeAll{ $0.id == targetID }
                            }
                            selection?.wrappedValue.remove(deleteTarget.id)
                            modelContext.delete(deleteTarget)
                        } catch { /* 取得に失敗したら、何も消さない */ }
                    }
                    deleteTarget = nil
                }
            } message: {
                Text("このイベントが付いた記録は残ります。この操作は取り消せません。")
            }
            .sheet(item: $editTarget) { event in
                EditNameSheet(
                    initialName: event.name,
                    otherNames: events.filter { $0.id != event.id }.map(\.name),
                    onSave: { event.name = $0 }
                )
            }
        }
        .navigationTitle("イベント")
        .navigationBarTitleDisplayMode(.inline)
        .background{
            Color(.systemGroupedBackground).ignoresSafeArea()
        }
        .animation(.easeInOut(duration: 0.1), value: searchName)
    }
}

#Preview {
    NavigationStack {
        EventManageView()
            .modelContainer(for: [LunchBox.self, Event.self, Who.self])
    }
}
