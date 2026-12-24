//
//  MonthCalendarView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/05.
//

import SwiftUI

struct MonthCalendarView: View {
    @Binding var monthGroups: [MonthGroup]
    @Binding var displayedMonth: Date
    let lunchesByDay: [Date: [LunchBox]]
    
    @State private var selectedLunch: LunchBox?
    @State private var createCell: DayCell?
    
    let calendar = Calendar.app
    let columns = Array(repeatElement(GridItem(.flexible(), spacing: 0), count: 7))
    
    /// 曜日の番号(0: 日曜 〜 6: 土曜)に合う文字色を返す
    private func weekdayColor(_ index: Int) -> Color {
        switch index {
        case 0: .red       // 日曜
        case 6: .blue      // 土曜
        default: .secondary
        }
    }
    
    var body: some View {
        VStack {
            LazyVGrid(columns: columns) {
                ForEach(Array(calendar.shortWeekdaySymbols.enumerated()), id: \.offset) { index, symbol in
                    Text("\(symbol)")
                        .foregroundStyle(weekdayColor(index))
                }
            }
            .padding(.bottom)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(.separator)
                    .frame(height: 0.5)
            }

            TabView(selection: $displayedMonth){
                ForEach(monthGroups) { monthGroup in
                    ScrollView {
                        LazyVGrid(columns: columns) {
                            ForEach(monthGroup.cells, id: \.self) { cell in
                                DayCellView(cell: cell, lunchesByDay: lunchesByDay,
                                            onSelect: { selectedLunch = $0 },
                                            onCreate: { createCell = $0 })
                            }
                        }
                        .frame(maxHeight: .infinity, alignment: .top)
                        .padding(.top, 8)
                    }
                    .scrollBounceBehavior(.basedOnSize)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
        .fullScreenCover(item: $createCell) { cell in
            CreateView(createDate: cell.date)
        }
        .sheet(item: $selectedLunch) { lunch in
            DetailView(lunches: lunchesByDay.values.flatMap { $0 }, startID: lunch.id)
        }
    }
}

// MARK: - カレンダーの日

struct DayCellView: View {
    @State var cell: DayCell
    let lunchesByDay: [Date: [LunchBox]]
    let onSelect: (LunchBox) -> Void
    let onCreate: (DayCell) -> Void
    let calendar = Calendar.app
    
    var firstLunch: LunchBox? {
        guard let date = cell.date else { return nil }
        return lunchesByDay[date]?.first
    }
    
    var isToday: Bool {
        guard let date = cell.date else { return false }
        return calendar.isDateInToday(date)
    }
    
    var body: some View {
        VStack(spacing: 4) {
            Button {
                guard cell.date != nil else { return }
                if let firstLunch {
                    onSelect(firstLunch)
                } else {
                    onCreate(cell)
                }
            } label: {
                VStack(spacing: 0) {
                    if let date = cell.date {
                        let day = calendar.component(.day, from: date)
                        if let lunches = lunchesByDay[date] {
                            if let lunch = lunches.first {
                                LunchMiniCard(lunch: lunch, label: day)
                                    .countLabel(lunches.count)
                                    .overlay {
                                        if isToday {
                                            RoundedRectangle(cornerRadius: 14)
                                                .strokeBorder(Color.accentColor, lineWidth: 2)
                                                .padding(-4)
                                        }
                                    }
                            }
                        } else { // その日に記録が一つもない場合、日付のみを表示
                            Text("\(day)")
                                .font(.subheadline)
                                .foregroundStyle(isToday ? .white : .primary)
                                .frame(width: 30, height: 30)
                                .background(isToday ? Color.accentColor : .clear, in: .circle)
                        }
                    } else { Text("") }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .frame(height: 72, alignment: .top)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .contentShape(.rect)
                .contextMenu {
                    if cell.date != nil {
                        Button {
                            onCreate(cell)
                        } label: {
                            Label("この日に記録を作成", systemImage: "plus")
                        }
                    }
                }
            }
            .buttonStyle(DayCellButtonStyle(hasLunch: firstLunch != nil))
            .disabled(cell.date == nil)
        }
        .frame(height: 84, alignment: .top)
    }
}

/// 押している間だけ、押せたことが分かる見た目にする(記録のない日は背景を薄く色づけ、記録のある日はカードを縮めて薄くする)
private struct DayCellButtonStyle: ButtonStyle {
    let hasLunch: Bool
    
    func makeBody(configuration: Configuration) -> some View {
        if hasLunch {
            configuration.label
                .scaleEffect(configuration.isPressed ? 0.94 : 1)
                .opacity(configuration.isPressed ? 0.7 : 1)
                .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
        } else {
            configuration.label.pressedBackground(configuration.isPressed)
        }
    }
}
