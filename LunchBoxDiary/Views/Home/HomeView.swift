//
//  HomeView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/05.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    private enum DisplayMode: String, CaseIterable {
        case calendar = "カレンダー"
        case list = "リスト"
    }
    
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \LunchBox.date) private var allLunches: [LunchBox]
    @Query(sort: \Who.name) private var whos: [Who]
    @Query(sort: \Event.name) private var events: [Event]
    
    @State private var monthGroups: [MonthGroup] = MonthGroup.makeGroups(Date(), nil)
    @State private var displayedMonth: Date = Calendar.app.startOfMonth(for: Date())
    @State private var showSetting: Bool = false
    @State private var displayMode: DisplayMode = .calendar
    @State private var showFilter: Bool = false
    @State private var filter: FilterState = FilterState()
    @State private var showDatePicker: Bool = false
    @State private var showNoRecordAlert = false
    @State private var noRecordMonth: Date?
    @State private var isShowCreate: Bool = false
    
    let calendar = Calendar.app
    private var filteredLunches: [LunchBox] {
        allLunches.filter(filter.matches)
    }
    private var lunchesByDay: [Date: [LunchBox]] {
        Dictionary(grouping: filteredLunches) { calendar.startOfDay(for: $0.date) }
    }
    private var selectedEventNames: String {
        events
            .filter { filter.eventIDs.contains($0.id) }
            .map(\.name)
            .joined(separator: "、")
    }
    private var sections: [MonthSection] {
        MonthSection.make(from: filteredLunches)
    }
    private func clearFilter() {
        filter.removeMissingFilter(whoIDs: Set(whos.map(\.id)), eventIDs: Set(events.map(\.id)))
    }
    
    var body: some View {
        VStack {
            HStack {
                Button { showSetting = true } label: {
                    Image(systemName: "gearshape")
                        .font(.title)
                        .frame(width: 44, height: 44)   // HIG の最小タップ範囲
                        .contentShape(.rect)            // 透明な部分もタップできるようにする
                }
                .accessibilityLabel("設定")
                .sheet(isPresented: $showSetting) {
                    // 仮。中身は設定ブランチで作成
                    Text("設定")
                }
                Spacer()
                Picker("表示", selection: $displayMode) {
                    ForEach(DisplayMode.allCases, id: \.self) { mode in
                        Text(mode.rawValue)
                    }
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 220)   // 幅固定だと文字サイズ拡大で切れるため、上限だけ指定
                Spacer()
                Button { showFilter = true } label: {
                    Image(systemName: filter.isActive ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                        .font(.title)
                        .frame(width: 44, height: 44)
                        .contentShape(.rect)
                }
                .accessibilityLabel("絞り込み")
                .sheet(isPresented: $showFilter) {
                    FilterView(filter: $filter, lunches: allLunches)
                        .presentationDetents([.medium, .large])
                        .presentationDragIndicator(.visible)
                }
            }
            .padding(.horizontal, 8)
            
            // 絞り込みラベル
            if filter.isActive {
                HStack(spacing: 4) {
                    Button { showFilter = true } label: {
                        HStack(spacing: 12) {
                            if let who = whos.first(where: { $0.id == filter.whoID }) {
                                Label(who.name, systemImage: "person")
                                    .lineLimit(1)
                                    .layoutPriority(1)
                            }
                            if !filter.eventIDs.isEmpty {
                                Label(selectedEventNames, systemImage: "flag")
                                    .lineLimit(1)
                            }
                            Spacer(minLength: 0)
                            Text("\(filteredLunches.count)件")
                                .foregroundStyle(.secondary)
                                .fixedSize()
                        }
                        .font(.subheadline)
                        .padding(.leading, 12)
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    Button { filter = FilterState() } label: {
                        Image(systemName: "xmark")
                            .frame(width: 44, height: 44)
                            .contentShape(.rect)
                    }
                    .accessibilityLabel("絞り込みを解除")
                }
                .background(Color.blue.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                .padding(.horizontal, 8)
            }
            
            HStack(alignment: .bottom) {
                let year = calendar.component(.year, from: displayedMonth)
                let month = calendar.component(.month, from: displayedMonth)
                VStack(alignment: .leading, spacing: 0) {
                    Text("\(year)年")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Button { showDatePicker = true } label: {
                        HStack(spacing: 5) {
                            Text("\(month)月")
                                .font(.largeTitle.bold())
                            Image(systemName: "chevron.down")
                                .foregroundStyle(.blue)
                        }
                    }
                    .buttonStyle(.plain)
                    .sheet(isPresented: $showDatePicker) {
                        DatePickerView(displayedMonth: $displayedMonth)
                            .presentationDetents([.height(300)])
                    }
                }

                Spacer()
                Group {
                    Button {
                        switch displayMode {
                        case .calendar: displayedMonth = calendar.monthByAdding(displayedMonth, -1)
                        case .list:
                            if let month = sections.previousMonth(before: displayedMonth) {
                                displayedMonth = month
                            }
                        }
                    } label: {
                        Image(systemName: "chevron.backward")
                            .frame(width: 44, height: 44)
                            .contentShape(.rect)
                    }
                    .disabled(displayMode == .list && sections.previousMonth(before: displayedMonth) == nil)
                    .accessibilityLabel(displayMode == .list ? "記録のある前の月" : "前の月")
                    Button {
                        switch displayMode {
                        case .calendar: displayedMonth = calendar.monthByAdding(displayedMonth, 1)
                        case .list:
                            if let month = sections.nextMonth(after: displayedMonth) {
                                displayedMonth = month
                            }
                        }
                    } label: {
                        Image(systemName: "chevron.forward")
                            .frame(width: 44, height: 44)
                            .contentShape(.rect)
                    }
                    .disabled(displayMode == .list && sections.nextMonth(after: displayedMonth) == nil)
                    .accessibilityLabel(displayMode == .list ? "記録のある次の月" : "次の月")
                }
            }
            .padding()
            switch displayMode {
            case .calendar: MonthCalendarView(monthGroups: $monthGroups, displayedMonth: $displayedMonth, lunchesByDay: lunchesByDay)
            case .list:
                if allLunches.isEmpty {
                    ContentUnavailableView {
                        BirdMascot()
                            .frame(width: 140, height: 140)
                            .accessibilityHidden(true)
                        Text("まだ記録がありません")
                            .font(.title2.bold())
                            .padding(.bottom, 8)
                    } description: {
                        Text("今日のお弁当を、1つ残してみましょう。\nここに、思い出が並んでいきます。")
                    } actions: {
                        Button {
                            isShowCreate = true
                        } label: {
                            Label("お弁当を記録する", systemImage: "plus")
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                    }
                    .padding(.bottom, 120)
                } else if filteredLunches.isEmpty {
                    ContentUnavailableView {
                        BirdMascot(isPuzzled: true)
                            .frame(width: 140, height: 140)
                            .accessibilityHidden(true)
                        Text("見つかりませんでした")
                            .font(.title2.bold())
                            .padding(.bottom, 8)
                    } description: {
                        Text("この条件に合う記録は、ありません。\n条件を、変えてみてください。")
                    } actions: {
                        Button {
                            filter = FilterState()
                        } label: {
                            Label("絞り込みを解除", systemImage: "line.3.horizontal.decrease.circle.fill")
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.large)
                    }
                    .padding(.bottom, 120)
                } else {
                    LunchListView(lunches: filteredLunches, displayedMonth: $displayedMonth)
                }
            }
        }
        .animation(.easeInOut(duration: 0.2), value: filter)
        .onChange(of: whos) { clearFilter() }
        .onChange(of: events) { clearFilter() }
        .onChange(of: displayedMonth) {
            monthGroups = MonthGroup.makeGroups(displayedMonth, monthGroups)
            if displayMode == .list, let near = sections.nearestMonth(to: displayedMonth), near != displayedMonth {
                noRecordMonth = displayedMonth
                showNoRecordAlert = true
            }
        }
        .alert("記録がありません", isPresented: $showNoRecordAlert) {
            Button("OK") {}
        } message: {
            if let month = noRecordMonth,
               let near = sections.nearestMonth(to: month) {
                Text("\(month.yearMonthText)には記録がなかったので、\(near.yearMonthText)に移動します。")
            }
        }
        .fullScreenCover(isPresented: $isShowCreate) {
            CreateView()
        }
    }
}

#Preview {
    HomeView()
        .modelContainer(for: [LunchBox.self, Event.self, Who.self], inMemory: true)
}
