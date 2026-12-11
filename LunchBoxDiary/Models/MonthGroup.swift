//
//  MonthGroup.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/05.
//

import Foundation

struct MonthGroup: Identifiable {
    var id: Date // 月初の00:00固定
    var cells: [DayCell]

    /// 引数dateから+-1月をMonthGroup配列にして返す
    static func makeGroups(_ date: Date, _ currentGroups: [MonthGroup]?) -> [MonthGroup] {
        let calendar = Calendar.app
        let monthStart = calendar.startOfMonth(for: date)
        var groups: [MonthGroup] = currentGroups ?? []

        if let currentGroups, let currentIndex = currentGroups.firstIndex(where: { $0.id == monthStart }) {
            // 0だった場合先月に移動した
            if currentIndex < 1 {
                if let prev = calendar.date(byAdding: .month, value: -1, to: monthStart){
                    groups.insert(make(prev), at: 0)
                    groups.removeLast()
                }
            } else if 1 < currentIndex { // 2だった場合来月に移動した
                if let next = calendar.date(byAdding: .month, value: 1, to: monthStart) {
                    groups.append(make(next))
                    groups.removeFirst()
                }
            }
        
            return groups
        }
        
        groups = [] // 古い３ヶ月を捨てる
        for i in -1..<2 {
            if let targetMonth = calendar.date(byAdding: .month, value: i, to: monthStart) {
                groups.append(make(targetMonth))
            }
        }

        return groups
    }

    /// 引数dateの月初 ~ 月末が入ったMonthGroupを返す
    static func make(_ date: Date) -> MonthGroup {
        let calendar = Calendar.app
        let monthStart = calendar.startOfMonth(for: date)
        var cells: [DayCell] = []

        let lastDay = calendar.endOfMonth(for: monthStart)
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
        for _ in cells.count..<42 {
            let extraRowBlanks = Array<DayCell>(repeating: DayCell(date: nil), count: 1)
            cells.append(contentsOf: extraRowBlanks)
        }

        let result: MonthGroup = MonthGroup(
            id: monthStart,
            cells: cells
        )

        return result
    }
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
