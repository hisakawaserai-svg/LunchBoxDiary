//
//  Array+App.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/03.
//

import Foundation

struct LunchDay: Identifiable {
    let day: Date
    let lunches: [LunchBox]
    var id: Date { day }
}

extension Array where Element == LunchBox {
    // 日付とタイトルでソートした[LunchDay]を作成
    func getLunchDays() -> [LunchDay] {
        Dictionary(grouping: self) { $0.date.startOfDay }
            .map { day, lunches in
                LunchDay(day: day, lunches: lunches.sorted {
                    ($0.title ?? defaultTitle) < ($1.title ?? defaultTitle)
                })
            }
            .sorted { $0.day < $1.day }
    }
}

extension Array where Element == MonthSection {
    /// months の中で、target に一番近い月初を返す(months が空なら nil)
    func nearestMonth(to target: Date) -> Date? {
        self.min { abs($0.month.timeIntervalSince(target)) < abs($1.month.timeIntervalSince(target)) }?.month
    }
    /// monthsの中で、targetよりも前の一番近い月を返す
    func previousMonth(before target: Date) -> Date? {
        self.last { $0.month < target }?.month
    }
    /// monthsの中で、targetよりも後の一番近い月を返す
    func nextMonth(after target: Date) -> Date? {
        self.first { target < $0.month }?.month
    }
}
