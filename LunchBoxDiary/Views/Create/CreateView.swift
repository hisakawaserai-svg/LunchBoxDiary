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
        _frameTheme = State(initialValue: lunch?.frame.theme ?? defaultTheme)
        _scrolledTheme = State(initialValue: lunch?.frame.theme ?? defaultTheme)
        _selectedEventIDs = State(initialValue: Set(lunch?.events?.map(\.id) ?? []))
        _selectedWhoID = State(initialValue: lunch?.who?.id)
        _uiImage = State(initialValue: UIImage(data: lunch?.image ?? Data()))
        _crop = State(initialValue: lunch?.crop ?? PhotoCrop())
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
    @State private var crop: PhotoCrop

    @State private var issues: [ValidationIssue] = []
    @State private var showPhotoSheet: Bool = false
    @State private var screenWidthPt: CGFloat = 0   // 写真の縮小に使う、画面の幅(pt)
    @FocusState private var focusedField: Field?
    @State private var isEditing = false
    @State private var showWho = false
    @State private var showEvent = false
    @State private var initial: Snapshot?
    @State private var showSaveAlert = false
    @State private var showIssueAlert = false
    
    private let defaultTheme: FrameTheme = FrameTheme(rawValue: UserDefaults.standard.string(forKey: StorageKey.defaultFrameTheme) ?? "") ?? .def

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
    private enum Field { case title, memo }
    private var current: Snapshot {
        Snapshot(title: title, memo: memo, date: date, whoID: selectedWhoID,
                 eventIDs: selectedEventIDs, colorHex: frameColor.hexString,
                 theme: frameTheme, crop: crop, mainImage: mainImage)
    }
    private var hasChanges: Bool { initial != nil && initial != current }
    private var saveAlertTitle: String {
        lunch == nil ? "保存しますか？" : "変更を保存しますか？"
    }
    
    private func save() {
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
                lunch.crop = crop
            } else {
                modelContext.insert(LunchBox(title: recordTitle, image: mainImage, thumbnail: thumbImage, date: date.startOfDay, memo: recordMemo, events: selectedEvents, who: selectedWho, frame: Frame(theme: frameTheme, color: frameColor.hexString), crop: crop))
            }
            dismiss()
        } else {
            showIssueAlert = true
        }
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
                if !isEditing {
                    ScrollView(.horizontal) {
                        LazyHStack(spacing: 16) {
                            ForEach(FrameTheme.allCases, id: \.self) { t in
                                FrameView(theme: t, color: frameColor, image: $uiImage, title: normalizedString(title), date: date)
                            }
                        }
                        .scrollTargetLayout()
                    }
                    .frame(height: frameHeight + 24)
                    .scrollPosition(id: $scrolledTheme)
                    .onChange(of: scrolledTheme) {
                        if let scrolledTheme { frameTheme = scrolledTheme }
                    }
                    .contentMargins(.horizontal, max((screenWidthPt - frameWidth) / 2, 0), for: .scrollContent)
                    .scrollTargetBehavior(.viewAligned)
                    .transition(.move(edge: .top).combined(with: .opacity))
                } else {
                    Button { focusedField = nil } label: {
                        CompactPreview(color: frameColor, image: uiImage, title: normalizedString(title), date: date, theme: frameTheme, crop: crop)
                            .padding(.horizontal, 16)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("入力を終えて、フレームを表示")
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
                Form {
                    Section {
                        VStack(alignment: .leading) {
                            TextField("タイトル", text: $title)
                                .focused($focusedField, equals: .title)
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
                        FullRowPicker(
                            picker: {
                                DatePicker("", selection: $date, displayedComponents: [.date])
                                    .accessibilityLabel("日付")
                            }
                        ) {
                            HStack {
                                Label("日付", systemImage: "calendar")
                                    .foregroundStyle(.primary)
                                Spacer()
                                Text(date.displayDate(.kanji))
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Button {
                            focusedField = nil
                            showWho = true
                        } label: {
                            HStack {
                                Label("誰に", systemImage: "person")
                                    .foregroundStyle(.primary)
                                Spacer()
                                Text(selectedWho?.name ?? "未選択")
                                    .foregroundStyle(.secondary)
                                Image(systemName: "chevron.right")
                                    .font(.footnote.weight(.semibold))
                                    .foregroundStyle(.tertiary)
                            }
                            .lineLimit(1)
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        Button {
                            focusedField = nil
                            showEvent = true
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
                                Image(systemName: "chevron.right")
                                    .font(.footnote.weight(.semibold))
                                    .foregroundStyle(.tertiary)
                            }
                            .lineLimit(1)
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                    }
                    .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
                    Section {
                        FullRowPicker(
                            picker: {
                                ColorPicker("", selection: $frameColor, supportsOpacity: false)
                                    .accessibilityLabel("フレーム色")
                            }
                        ) {
                            HStack {
                                Label("フレーム色", systemImage: "paintpalette")
                                    .foregroundStyle(.primary)
                                Spacer()
                                Circle().fill(frameColor)
                                    .frame(width: 28, height: 28)
                                    .overlay { Circle().stroke(.secondary) }
                            }
                        }
                    }
                    Section("メモ") {
                        TextField("メモ", text: $memo, axis: .vertical)
                            .lineLimit(3...6)
                            .focused($focusedField, equals: .memo)
                    }
                }
                .navigationDestination(isPresented: $showWho) {
                    WhoManageView(selection: $selectedWhoID)
                }
                .navigationDestination(isPresented: $showEvent) {
                    EventManageView(selection: $selectedEventIDs)
                }
                .listSectionSpacing(.compact)
                .scrollDismissesKeyboard(.interactively)
                .safeAreaInset(edge: .bottom) {
                    if focusedField != nil {
                        HStack {
                            Spacer()
                            Button { focusedField = nil } label: {
                                Text("完了")
                                    .foregroundStyle(Color.accentColor)
                                    .padding(.horizontal, 16)
                                    .frame(minHeight: 44)
                                    .background(.regularMaterial, in: Capsule())
                                    .contentShape(Capsule())
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 4)
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            if hasChanges { showSaveAlert = true } else { dismiss() }
                        } label: { Image(systemName: "xmark") }
                        .accessibilityLabel("閉じる")
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { showPhotoSheet = true } label: { Image(systemName: "camera") }
                            .accessibilityLabel(uiImage == nil ? "写真を追加" : "写真を変更")
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("保存") { save() }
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
        .onChange(of: focusedField) {
            withAnimation(.easeInOut(duration: 0.25)) {
                isEditing = (focusedField != nil)
            }
        }
        .onGeometryChange(for: CGFloat.self, of: { $0.size.width }) { newWidthPt in
            screenWidthPt = newWidthPt
        }
        .sheet(isPresented: $showPhotoSheet) {
            PhotoSourceSheet(
                uiImage: Binding(
                    get: { uiImage },
                    set: { uiImage = $0; crop = PhotoCrop() }
                ),
                screenWidthPt: screenWidthPt
            )
                .presentationDetents([.height(220)])
        }
        .onAppear { if initial == nil { initial = current } }
        .alert(saveAlertTitle, isPresented: $showSaveAlert) {
            Button("保存") { save() }
            Button("破棄", role: .destructive) { dismiss() }
            Button("編集を続ける", role: .cancel) {}
        }
        .alert("保存できません", isPresented: $showIssueAlert) {
            Button("OK") {}
        } message: {
            Text(issues.map(\.message).joined(separator: "\n"))
        }
        .environment(\.canRotatePhoto, true)
        .environment(\.addPhotoAction, { showPhotoSheet = true })
        .environment(\.photoIssue, issues.contains(.noImage) ? .noImage : nil)
        .environment(\.photoCrop, $crop)
    }
}

private struct Snapshot: Equatable {
    var title: String
    var memo: String
    var date: Date
    var whoID: UUID?
    var eventIDs: Set<UUID>
    var colorHex: String
    var theme: FrameTheme
    var crop: PhotoCrop
    var mainImage: Data?
}

#Preview {
    CreateView()
        .modelContainer(for: [LunchBox.self, Event.self, Who.self])
}
