//
//  WhoManageView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/11/18.
//

import SwiftUI
import SwiftData

struct WhoManageView: View {
    let selection: Binding<UUID?>?
    init(selection: Binding<UUID?>? = nil) { self.selection = selection }
    @Query private var whos: [Who]
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismissSearch) private var dismissSearch
    
    @State private var searchName: String = ""
    @State private var deleteTarget: Who?
    @State private var isShowDeleteAlert = false
    @State private var editTarget: Who?
    
    private var filteredWho: [Who] {
        let sorted = whos.sortedByName()
        if trimmedName == "" { return sorted }
        return sorted.filter { $0.name.localizedStandardContains(trimmedName) }
    }
    private var trimmedName: String {
        searchName.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    private var nameCheck: NameCheckResult {
        NameCheckResult.checkName(trimmedName, existing: whos.map(\.name))
    }
    
    private func addWho() {
        let who = Who(name: trimmedName)
        modelContext.insert(who)
        if selection != nil { selection?.wrappedValue = who.id }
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
                        Image(systemName: "person")
                            .font(.title2)
                            .foregroundStyle(Color.accentColor)
                            .frame(width: 56, height: 56)
                            .background(Color.accentColor.opacity(0.12), in: .circle)
                            .accessibilityHidden(true)
                        
                        Text("お弁当を渡す相手の名前を登録します。")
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
                        Button { addWho() } label: {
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
                    ForEach(filteredWho) { who in
                        let isOn = selection?.wrappedValue == who.id
                        Button {
                            if isOn {
                                selection?.wrappedValue = nil
                            } else {
                                selection?.wrappedValue = who.id
                            }
                        } label: {
                            HStack {
                                Text(who.name)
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
                                deleteTarget = who
                                isShowDeleteAlert = true
                            } label: {
                                Label("削除", systemImage: "trash")
                            }
                            .tint(.red)
                            
                            Button { editTarget = who } label: {
                                Label("編集", systemImage: "pencil")
                            }
                        }
                        .contextMenu {
                            Button { editTarget = who } label: {
                                Label("編集", systemImage: "pencil")
                            }
                            Button(role: .destructive) {
                                deleteTarget = who
                                isShowDeleteAlert = true
                            } label: {
                                Label("削除", systemImage: "trash")
                            }
                        }
                    }
                } header: {
                    HStack {
                        Text(trimmedName.isEmpty ? "登録済み(\(filteredWho.count)人)" : "検索結果(\(filteredWho.count)人)")
                        Spacer()
                        if selection != nil {
                            Text(selection?.wrappedValue != nil ? "1人選択中" : "選択なし")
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
                            predicate: #Predicate { $0.who?.id == targetID }
                        )
                        
                        do {
                            let lunches = try modelContext.fetch(descriptor)
                            for lunch in lunches {
                                lunch.who = nil
                            }
                            if selection?.wrappedValue == deleteTarget.id {
                                selection?.wrappedValue = nil
                            }
                            modelContext.delete(deleteTarget)
                        } catch { /* 取得に失敗したら、何も消さない */ }
                    }
                    deleteTarget = nil
                }
            } message: {
                Text("この人が付いた記録は残ります。この操作は取り消せません。")
            }
            .sheet(item: $editTarget) { who in
                EditNameSheet(
                    initialName: who.name,
                    otherNames: whos.filter { $0.id != who.id }.map(\.name),
                    onSave: { who.name = $0 }
                )
            }
        }
        .navigationTitle("誰に")
        .navigationBarTitleDisplayMode(.inline)
        .background{
            Color(.systemGroupedBackground).ignoresSafeArea()
        }
        .animation(.easeInOut(duration: 0.1), value: searchName)
    }
}

#Preview {
    NavigationStack {
        WhoManageView()
            .modelContainer(for: [LunchBox.self, Event.self, Who.self])
    }
}
