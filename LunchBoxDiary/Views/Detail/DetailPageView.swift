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
    
    var body: some View {
        VStack {
            Form {
                Section {
                    FrameView(theme: lunch.frame.theme, color: Color(hex: lunch.frame.color) ?? FrameDefaults.color, image: $uiImage, title: lunch.title, date: lunch.date)
                        .frame(maxWidth: .infinity)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                }
                Section {
                    Text(lunch.title ?? defaultTitle)
                }
                Section {
                    LabeledContent {
                        Text(lunch.date.displayDate(.kanji))
                            .foregroundStyle(.secondary)
                    } label: {
                        Label("日付", systemImage: "calendar")
                            .foregroundStyle(.primary)
                    }
                    LabeledContent {
                        Text(lunch.who?.name ?? "なし")
                            .foregroundStyle(.secondary)
                    } label: {
                        Label("誰に", systemImage: "person")
                            .foregroundStyle(.primary)
                    }
                    LabeledContent {
                        Text(lunch.eventNames.isEmpty ? "なし" : lunch.eventNames)
                            .foregroundStyle(.secondary)
                    } label: {
                        Label("イベント", systemImage: "flag")
                            .foregroundStyle(.primary)
                    }
                }
                .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
                Section("メモ") {
                    Text(lunch.memo ?? "なし").foregroundStyle(.secondary)
                }
            }
            // 実機(iOS 27.3.1)で横スクロールの中の Form の左右の余白が消えるため、固定にする
            .contentMargins(.horizontal, 20, for: .scrollContent)
        }
        .listSectionSpacing(.compact)
        .background(Color(.systemGroupedBackground))
        .task(id: lunch.image) { uiImage = UIImage(data: lunch.image) }
    }
}
