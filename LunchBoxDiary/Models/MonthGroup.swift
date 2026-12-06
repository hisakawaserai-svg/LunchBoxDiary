//
//  MonthGroup.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/05.
//

import Foundation

/// 引数dateから+-1月をMonthGroup配列にして返す
func getMonthGroups(_ date: Date, _ currentGroups: [MonthGroup]?) -> [MonthGroup] {
    let calendar = Calendar.current
    let monthStart = startOfMonth(date)
    var groups: [MonthGroup] = currentGroups ?? []
    
    if let currentGroups {
        let currentIndex = currentGroups.firstIndex(where: { $0.id == monthStart }) ?? 0
        // 0だった場合先月に移動した
        if currentIndex < 1 {
            if let prev = calendar.date(byAdding: .month, value: -1, to: monthStart){
                groups.insert(makeMonthGroup(prev), at: 0)
                groups.removeLast()
            }
        } else if 1 < currentIndex { // 2だった場合来月に移動した
            if let next = calendar.date(byAdding: .month, value: 1, to: monthStart) {
                groups.append(makeMonthGroup(next))
                groups.removeFirst()
            }
        }
        
        return groups
    }
    
    for i in -1..<2 {
        if let targetMonth = calendar.date(byAdding: .month, value: i, to: monthStart) {
            groups.append(makeMonthGroup(targetMonth))
        }
    }

    return groups
}

/// 引数dateの月初 ~ 月末が入ったMonthGroupを返す
func makeMonthGroup(_ date: Date) -> MonthGroup {
    let calendar = Calendar.current
    let monthStart = startOfMonth(date)
    var cells: [DayCell] = []
    
    let lastDay = endOfMonth(monthStart)
    let daysInMonth = calendar.component(.day, from: lastDay)
    let monthComponents = calendar.dateComponents([.year, .month], from: monthStart)
    
    for i in 1..<daysInMonth + 1 {
        let components = DateComponents(year: monthComponents.year, month: monthComponents.month, day: i)
        let date = calendar.date(from: components)
        
        let cell = DayCell(date: date)
        cells.append(cell)
    }

    // 曜日を合わせるため、前からnilを追加(日曜日から始まる)
    let firstWeekday = calendar.component(.weekday, from: monthStart)
    let leadingBlanks = Array<DayCell>(repeating: DayCell(date: nil), count: (firstWeekday - 1))
    cells.insert(contentsOf: leadingBlanks, at: 0)

    // 全て含め42個の6行構成にするため後ろにnilを追加 / 5行目 or 6行目
    let lastWeekday = calendar.component(.weekday, from: lastDay)
    let trailingBlanks = Array<DayCell>(repeating: DayCell(date: nil), count: (7 - lastWeekday))
    cells.append(contentsOf: trailingBlanks)

    // 5行目で終わっていた場合、42個で統一したいため6行目を全てnilで埋める
    if cells.count <= 35 {
        let extraRowBlanks = Array<DayCell>(repeating: DayCell(date: nil), count: 7)
        cells.append(contentsOf: extraRowBlanks)
    }
    
    let result: MonthGroup = MonthGroup(
        id: monthStart,
        cells: cells
    )
    
    return result
}

/// 引数dateを月初にし時間を00:00して返す
func startOfMonth(_ date: Date) -> Date {
    let calendar = Calendar.current
    
    let components = calendar.dateComponents([.year, .month], from: date)
    if let firstDay = calendar.date(from: DateComponents(year: components.year, month: components.month, day: 1)) {
        let result = calendar.startOfDay(for: firstDay)
        
        return result
    }
    return date
}

/// 引数dateと同じ月の最終日を返す
func endOfMonth(_ date: Date) -> Date {
    let calendar = Calendar.current
    if let nextMonth = calendar.date(byAdding: .month, value: 1, to: date) {
        let components = calendar.dateComponents([.year, .month], from: nextMonth)
        // day: 0を指定すると前の月の最終日になる
        let lastDay = DateComponents(year: components.year, month: components.month, day: 0)
        let result = calendar.date(from: lastDay)
        
        return result ?? date
    }
    
    return date
}

/// 引数dateをoffset分(月単位)移動した後の月初を返す
func monthByAdding(_ date: Date, _ offset: Int) -> Date {
    let calendar = Calendar.current
    let monthStart = startOfMonth(date)
    
    if let movedMonth = calendar.date(byAdding: .month, value: offset, to: monthStart) {
        print(movedMonth)
        return movedMonth
    }
    return monthStart
}

struct MonthGroup: Identifiable {
    var id: Date // 月初の00:00固定
    var cells: [DayCell]
}
struct DayCell: Identifiable, Hashable {
    let id = UUID()
    let date: Date?
}

// 表示用に7つの配列に分割する
extension Array {
    func chunked(into size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}
