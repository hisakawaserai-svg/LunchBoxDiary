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
                    FrameView(theme: lunch.frame.theme, color: Color(hex: lunch.frame.color) ?? .pink, image: $uiImage, title: lunch.title, date: lunch.date)
                        .frame(maxWidth: .infinity)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                }
                Section {
                    Text(lunch.title ?? defaultTitle)
                }
                Section {
                    HStack {
                        Label("日付", systemImage: "calendar")
                            .foregroundStyle(.primary)
                        Spacer()
                        Text(lunch.date.displayDate(.kanji))
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Label("誰に", systemImage: "person")
                            .foregroundStyle(.primary)
                        Spacer()
                        Text(lunch.who?.name ?? "なし")
                            .foregroundStyle(.secondary)
                    }
                    .lineLimit(1)
                    .contentShape(.rect)
                    HStack {
                        Label("イベント", systemImage: "flag")
                            .foregroundStyle(.primary)
                        Spacer()
                        Text(lunch.eventNames.isEmpty ? "なし" : lunch.eventNames)
                            .foregroundStyle(.secondary)
                    }
                }
                .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
                Section("メモ") {
                    Text(lunch.memo ?? "なし").foregroundStyle(.secondary)
                }
            }
        }
        .listSectionSpacing(.compact)
        .background(Color(.systemGroupedBackground))
        .task(id: lunch.image) { uiImage = UIImage(data: lunch.image) }
    }
}
