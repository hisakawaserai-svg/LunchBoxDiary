//
//  MonthGroup.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/05.
//

import Foundation

/// 引数dateから+-1月をMonthGroup配列にして返す
func getMonthGroups(_ date: Date, _ group: [MonthGroup]?) -> [MonthGroup] {
    let calendar = Calendar.current
    let d = firstDate(date)
    var g: [MonthGroup] = group ?? []
    
    if let group {
        let fi = group.firstIndex(where: { $0.id == d }) ?? 0
        // 0だった場合先月に移動した
        if fi < 1 {
            if let prev = calendar.date(byAdding: .month, value: -1, to: d){
                g.insert(daysInMonth(prev), at: 0)
                g.removeLast()
            }
        } else if 1 < fi { // 2だった場合来月に移動した
            if let next = calendar.date(byAdding: .month, value: 1, to: d) {
                g.append(daysInMonth(next))
                g.removeFirst()
            }
        }
        
        return g
    }
    
    for i in -1..<2 {
        if let newDate = calendar.date(byAdding: .month, value: i, to: d) {
            g.append(daysInMonth(newDate))
        }
    }

    return g
}

/// 引数dateの月初 ~ 月末が入ったMonthGroupを返す
func daysInMonth(_ date: Date) -> MonthGroup {
    let calendar = Calendar.current
    let d = firstDate(date)
    var g: [DateItem] = []
    
    let lastDate = getLastDate(d)
    let lastDateInt = calendar.component(.day, from: lastDate)
    let dateComponents = calendar.dateComponents([.year, .month], from: d)
    
    for i in 1..<lastDateInt + 1 {
        let day = DateComponents(year: dateComponents.year, month: dateComponents.month, day: i)
        let resultDay = calendar.date(from: day)
        
        let di = DateItem(date: resultDay)
        g.append(di)
    }

    // 曜日を合わせるため、前からnilを追加(日曜日から始まる)
    let firstWeekday = calendar.component(.weekday, from: d)
    let leadingBlanks = Array<DateItem>(repeating: DateItem(date: nil), count: (firstWeekday - 1))
    g.insert(contentsOf: leadingBlanks, at: 0)

    // 全て含め42個の6行構成にするため後ろにnilを追加 / 5行目 or 6行目
    let lastWeekday = calendar.component(.weekday, from: lastDate)
    let trailingBlanks1 = Array<DateItem>(repeating: DateItem(date: nil), count: (7 - lastWeekday))
    g.append(contentsOf: trailingBlanks1)

    // 5行目で終わっていた場合、42個で統一したいため6行目を全てnilで埋める
    if g.count <= 35 {
        let trailingBlanks2 = Array<DateItem>(repeating: DateItem(date: nil), count: 7)
        g.append(contentsOf: trailingBlanks2)
    }
    
    let result: MonthGroup = MonthGroup(
        id: d,
        dates: g
    )
    
    return result
}

/// 引数dateを月初にし時間を00:00して返す
func firstDate(_ date: Date) -> Date {
    let calendar = Calendar.current
    
    let dateComponents = calendar.dateComponents([.year, .month], from: date)
    if let d = calendar.date(from: DateComponents(year: dateComponents.year, month: dateComponents.month, day: 1)) {
        let result = calendar.startOfDay(for: d)
        
        return result
    }
    return date
}

/// 引数dateと同じ月の最終日を返す
func getLastDate(_ date: Date) -> Date {
    let calendar = Calendar.current
    if let d = calendar.date(byAdding: .month, value: 1, to: date) {
        let dateComponents = calendar.dateComponents([.year, .month], from: d)
        // day: 0を指定すると前の月の最終日になる
        let lastDate = DateComponents(year: dateComponents.year, month: dateComponents.month, day: 0)
        let result = calendar.date(from: lastDate)
        
        return result ?? date
    }
    
    return date
}

/// 引数dateをoffset分(月単位)移動した後の月初を返す
func getDestMonth(_ date: Date, _ offset: Int) -> Date {
    let calendar = Calendar.current
    let d = firstDate(date)
    
    if let destDate = calendar.date(byAdding: .month, value: offset, to: d) {
        print(destDate)
        return destDate
    }
    return d
}

struct MonthGroup: Identifiable {
    var id: Date // 月初の00:00固定
    var dates: [DateItem]
}
struct DateItem: Identifiable, Hashable {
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
