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
    @Query(sort: \Who.name) private var whos: [Who]
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismissSearch) private var dismissSearch
    
    @State private var searchName: String = ""
    
    private var filteredWho: [Who] {
        if searchName == "" {
            return whos
        }
        return whos.filter { $0.name.localizedStandardContains(searchName) }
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
            List {
                if searchName == "" {
                    VStack {
                        Image(systemName: "person")
                            .font(.title2)
                            .foregroundStyle(Color.accentColor)
                            .frame(width: 56, height: 56)
                            .background(.blue.opacity(0.12), in: .circle)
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
                                    .foregroundStyle(.blue)
                                    .frame(width: 18)
                                    .accessibilityHidden(true)
                            }
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .deleteDisabled(selection != nil)
                        .accessibilityAddTraits(isOn ? .isSelected : [])
                    }
                    .onDelete{ offsets in
                        for index in offsets {
                            modelContext.delete(filteredWho[index])
                        }
                    }
                } header: {
                    HStack {
                        Text("登録済み(\(filteredWho.count)人)")
                        Spacer()
                        if selection != nil {
                            Text(selection?.wrappedValue != nil ? "1人選択中" : "選択なし")
                        }
                    }
                }
                
                if nameCheck == .ok {
                    Section {
                        Button { addWho() } label: {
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
        .navigationTitle("誰に")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(.systemGroupedBackground), ignoresSafeAreaEdges: .vertical)
    }
}

#Preview {
    NavigationStack {
        WhoManageView()
            .modelContainer(for: [LunchBox.self, Event.self, Who.self])
    }
}
