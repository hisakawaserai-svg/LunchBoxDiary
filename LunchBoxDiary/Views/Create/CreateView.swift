//
//  CreateView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/11/11.
//

import SwiftUI
import SwiftData

struct CreateView: View {
    private var lunch: LunchBox?
    init(lunch: LunchBox? = nil, createDate: Date? = nil) {
        self.lunch = lunch

        _title = State(initialValue: lunch?.title ?? "")
        _mainImage = State(initialValue: lunch?.image)
        _thumbImage = State(initialValue: lunch?.thumbnail)
        _date = State(initialValue: lunch?.date ?? createDate ?? Date())
        _memo = State(initialValue: lunch?.memo ?? "")
        _frameColor = State(initialValue: Color(hex: lunch?.frame.color ?? "#FF2D55") ?? .pink)
        _frameTheme = State(initialValue: lunch?.frame.theme ?? .def)
        _scrolledTheme = State(initialValue: lunch?.frame.theme ?? .def)
        _selectedEventIDs = State(initialValue: Set(lunch?.events?.map(\.id) ?? []))
        _selectedWhoID = State(initialValue: lunch?.who?.id)
        _uiImage = State(initialValue: UIImage(data: lunch?.image ?? Data()))
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.displayScale) private var scale  // 1ポイントあたりのpx数

    @Query private var events: [Event]
    @Query private var whos: [Who]

    @State private var title: String
    @State private var date: Date
    @State private var memo: String
    @State private var selectedWhoID: UUID?
    @State private var selectedEventIDs: Set<UUID>
    @State private var frameColor: Color
    @State private var frameTheme: FrameTheme
    @State private var scrolledTheme: FrameTheme?
    @State private var uiImage: UIImage?
    @State private var mainImage: Data?
    @State private var thumbImage: Data?

    @State private var issues: [ValidationIssue] = []
    @State private var showPhotoSheet: Bool = false
    @State private var screenWidthPt: CGFloat = 0   // 写真の縮小に使う、画面の幅(pt)
    @State private var colorLabelSize: CGSize = .zero
    @State private var pickerSize: CGSize = .zero

    private var selectedEvents: [Event] {
        events.filter { selectedEventIDs.contains($0.id) }
    }
    private var selectedEventsSummary: String {
        let names = selectedEvents.map(\.name).sorted()
        guard let first = names.first else { return "未選択" }
        return first
    }
    private var selectedWho: Who? {
        whos.first { $0.id == selectedWhoID }
    }
    private var titleCount: Int { validChar(title) }
    private var pickerScale: CGSize {
        guard pickerSize.width > 0, pickerSize.height > 0 else {
            return CGSize(width: 1, height: 1)
        }
        return CGSize(
            width: colorLabelSize.width / pickerSize.width,
            height: colorLabelSize.height / pickerSize.height
        )
    }

    @ViewBuilder private func textIssue(_ validation: ValidationIssue) -> some View {
        if issues.contains(validation) {
            Text(validation.message)
                .font(.caption)
                .foregroundColor(.red)
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView(.horizontal) {
                    LazyHStack(spacing: 16) {
                        ForEach(FrameTheme.allCases, id: \.self) { t in
                            FrameView(theme: t, color: frameColor, image: $uiImage, title: normalizedString(title), date: date)
                        }
                    }
                    .scrollTargetLayout()
                }
                .background(Color(.systemGroupedBackground))
                .frame(height: frameHeight + 24)
                .scrollPosition(id: $scrolledTheme)
                .onChange(of: scrolledTheme) {
                    if let scrolledTheme { frameTheme = scrolledTheme }
                }
                .contentMargins(.horizontal, max((screenWidthPt - frameWidth) / 2, 0), for: .scrollContent)
                .scrollTargetBehavior(.viewAligned)
                Form {
                    Section {
                        VStack(alignment: .leading) {
                            TextField("タイトル", text: $title)
                            HStack {
                                if issues.contains(.charLimit) {
                                    textIssue(.charLimit)
                                } else {
                                    Text("全角は2文字分")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Text("\(titleCount) / \(titleMaxLength)")
                                    .font(.caption)
                                    .foregroundColor(titleCount > titleMaxLength ? .red : .secondary)
                            }
                        }
                    }
                    Section {
                        DatePicker(selection: $date, displayedComponents: [.date]) {
                            Label("日付", systemImage: "calendar")
                                .foregroundStyle(.primary)
                        }
                        NavigationLink {
                            WhoManageView(selection: $selectedWhoID)
                        } label: {
                            HStack {
                                Label("誰に", systemImage: "person")
                                    .foregroundStyle(.primary)
                                Spacer()
                                Text(selectedWho?.name ?? "未選択")
                                    .foregroundStyle(.secondary)
                            }
                            .lineLimit(1)
                        }
                        NavigationLink {
                            EventManageView(selection: $selectedEventIDs)
                        } label: {
                            HStack {
                                Label("イベント", systemImage: "flag")
                                    .foregroundStyle(.primary)
                                Spacer()
                                Text(selectedEventsSummary)
                                    .foregroundStyle(.secondary)
                                if selectedEvents.count > 1 {
                                    Text("他\(selectedEvents.count - 1)件")
                                        .fixedSize()
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .lineLimit(1)
                        }
                    }
                    .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
                    Section {
                        // ColorPicker は色見本の部分しかタップできない(contentShape も効かない)。
                        // そこで本物を行全体に拡大して下に置き、見た目の行で覆っている。
                        ZStack {
                            ColorPicker("", selection: $frameColor, supportsOpacity: false)
                                .labelsHidden()
                                .onGeometryChange(for: CGSize.self) { $0.size } action: { pickerSize = $0 }
                                .scaleEffect(x: pickerScale.width, y: pickerScale.height)
                                .accessibilityLabel("フレーム色")
                            HStack {
                                Label("フレーム色", systemImage: "paintpalette")
                                    .foregroundStyle(.primary)
                                Spacer()
                                Circle().fill(frameColor)
                                    .frame(width: 28, height: 28)
                                    .overlay {
                                        Circle().stroke(.secondary)
                                    }
                            }
                            .background(Color(uiColor: .secondarySystemGroupedBackground))
                            .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                            .onGeometryChange(for: CGSize.self) { $0.size } action: { colorLabelSize = $0 }
                        }
                    }
                    Section("メモ") {
                        TextField("メモ", text: $memo, axis: .vertical)
                            .lineLimit(3...6)
                    }
                }
                .listSectionSpacing(.compact)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button { dismiss() } label: { Image(systemName: "xmark") }
                            .accessibilityLabel("閉じる")
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { showPhotoSheet = true } label: { Image(systemName: "camera") }
                            .accessibilityLabel(uiImage == nil ? "写真を追加" : "写真を変更")
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("保存") {
                            let recordTitle = normalizedString(title)
                            let recordMemo = normalizedString(memo)
                            
                            issues = ValidationIssue.validate(title: recordTitle ?? "", mainImage: mainImage, thumbImage: thumbImage)
                            
                            if issues.isEmpty, let mainImage, let thumbImage {
                                if let lunch {
                                    lunch.title = recordTitle
                                    lunch.image = mainImage
                                    lunch.thumbnail = thumbImage
                                    lunch.date = date.startOfDay
                                    lunch.memo = recordMemo
                                    lunch.events = selectedEvents
                                    lunch.who = selectedWho
                                    lunch.frame.theme = frameTheme
                                    lunch.frame.color = frameColor.hexString
                                } else {
                                    modelContext.insert(LunchBox(title: recordTitle, image: mainImage, thumbnail: thumbImage, date: date.startOfDay, memo: recordMemo, events: selectedEvents, who: selectedWho, frame: Frame(theme: frameTheme, color: frameColor.hexString)))
                                }
                                dismiss()
                            }
                        }
                    }
                }
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea(edges: .top))
        }
        .onChange(of: uiImage) {
            let data = uiImage?.jpegData(compressionQuality: 1) ?? Data()
            mainImage = try? shrinkAndComp(data, px: screenWidthPx(scale: scale, pt: screenWidthPt))
            thumbImage = try? shrinkAndComp(data)
        }
        .onGeometryChange(for: CGFloat.self, of: { $0.size.width }) { newWidthPt in
            screenWidthPt = newWidthPt
        }
        .sheet(isPresented: $showPhotoSheet) {
            PhotoSourceSheet(uiImage: $uiImage, screenWidthPt: screenWidthPt)
                .presentationDetents([.height(220)])
        }
        .environment(\.canRotatePhoto, true)
        .environment(\.addPhotoAction, { showPhotoSheet = true })
        .environment(\.photoIssue, issues.contains(.noImage) ? .noImage : nil)
    }
}

#Preview {
    CreateView()
        .modelContainer(for: [LunchBox.self, Event.self, Who.self])
}
