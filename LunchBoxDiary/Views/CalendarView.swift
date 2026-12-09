//
//  CalendarView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/05.
//

import SwiftUI
import SwiftData

struct CalendarView: View {
    private enum DisplayMode: String, CaseIterable {
        case calendar = "カレンダー"
        case list = "リスト"
    }
    
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \LunchBox.date) private var allLunches: [LunchBox]
    
    @State private var monthGroups: [MonthGroup] = MonthGroup.makeGroups(Date(), nil)
    @State private var displayedMonth: Date = Calendar.app.startOfMonth(for: Date())
    @State private var showSetting: Bool = false
    @State private var displayMode: DisplayMode = .calendar
    
    let calendar = Calendar.app
    var lunchesByDay: [Date: [LunchBox]] {
        Dictionary(grouping: allLunches) { calendar.startOfDay(for: $0.date)}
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
            }
            HStack(alignment: .bottom) {
                let year = calendar.component(.year, from: displayedMonth)
                let month = calendar.component(.month, from: displayedMonth)
                VStack(alignment: .leading, spacing: 0) {
                    Text("\(year)年")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("\(month)月")
                        .font(.largeTitle.bold())
                }
                Spacer()
                Group {
                    Button {
                        displayedMonth = calendar.monthByAdding(displayedMonth, -1)
                        monthGroups = MonthGroup.makeGroups(displayedMonth, monthGroups)
                    } label: {
                        Image(systemName: "chevron.backward")
                            .frame(width: 44, height: 44)
                            .contentShape(.rect)
                    }
                    Button {
                        displayedMonth = calendar.monthByAdding(displayedMonth, 1)
                        monthGroups = MonthGroup.makeGroups(displayedMonth, monthGroups)
                    } label: {
                        Image(systemName: "chevron.forward")
                            .frame(width: 44, height: 44)
                            .contentShape(.rect)
                    }
                }
            }
            .padding()
            MonthCalendarView(monthGroups: $monthGroups, displayedMonth: $displayedMonth, lunchesByDay: lunchesByDay)
        }
    }
}

#Preview {
    CalendarView()
        .modelContainer(for: [LunchBox.self, Event.self, Who.self], inMemory: true)
}
