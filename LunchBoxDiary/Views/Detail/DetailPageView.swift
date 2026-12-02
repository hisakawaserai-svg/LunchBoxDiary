//
//  DetailPageView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/01.
//

import SwiftUI
import SwiftData

struct DetailPageView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let lunch: LunchBox
    @State private var uiImage: UIImage?
    
    private var eventNames: String {
        let names = lunch.events?.map(\.name).sorted() ?? []
        return names.isEmpty ? "なし" : names.joined(separator: "、")
    }
    
    @State private var isShowDeleteAlert: Bool = false
    
    var body: some View {
        VStack {
            Form {
                Section {
                    FrameView(theme: lunch.frame.theme, color: Color(hex: lunch.frame.color) ?? .pink, image: $uiImage, title: lunch.title, date: lunch.date)
                        .frame(maxWidth: .infinity)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                }
                Section {
                    // イベント
                    HStack {
                        Text("イベント")
                        Spacer()
                        Text(eventNames)
                            .foregroundColor(.secondary)
                    }
                    
                    // 誰に
                    HStack {
                        Text("誰に")
                        Spacer()
                        Text(lunch.who?.name ?? "なし")
                            .foregroundColor(.secondary)
                    }
                    
                    // メモ
                    VStack(alignment: .leading) {
                        Text("メモ")
                        Text(lunch.memo ?? "なし")
                            .foregroundColor(.secondary)
                    }
                }
                Section {
                    Button(role: .destructive) {
                        isShowDeleteAlert = true
                    } label: {
                        HStack {
                            Image(systemName: "trash")
                            Text("この記録を削除")
                        }
                    }
                }
            }
        }
        .background(Color(.systemGroupedBackground))
        .task(id: lunch.image) { uiImage = UIImage(data: lunch.image) }
        .alert("この記録を削除しますか？", isPresented: $isShowDeleteAlert) {
            Button("キャンセル", role: .cancel) {}
            Button("削除", role: .destructive) {
                modelContext.delete(lunch)
                dismiss()
            }
        } message: {
            Text("この記録と写真はすべて削除され、復元できません。")
        }
    }
    
}
