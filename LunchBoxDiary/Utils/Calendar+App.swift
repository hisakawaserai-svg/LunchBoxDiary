//
//  Calendar+App.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/11/12.
//

import SwiftUI

extension Calendar {
    static let app: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "ja_JP")
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        return calendar
    }()

    /// 引数dateを月初にし時間を00:00して返す
    func startOfMonth(for date: Date) -> Date {
        let components = dateComponents([.year, .month], from: date)
        if let firstDay = self.date(from: DateComponents(year: components.year, month: components.month, day: 1)) {
            let result = startOfDay(for: firstDay)

            return result
        }
        return date
    }

    /// 引数dateと同じ月の最終日を返す
    func endOfMonth(for date: Date) -> Date {
        if let nextMonth = self.date(byAdding: .month, value: 1, to: date) {
            let components = dateComponents([.year, .month], from: nextMonth)
            // day: 0を指定すると前の月の最終日になる
            let lastDay = DateComponents(year: components.year, month: components.month, day: 0)
            let result = self.date(from: lastDay)

            return result ?? date
        }

        return date
    }

    /// 引数dateをoffset分(月単位)移動した後の月初を返す
    func monthByAdding(_ date: Date, _ offset: Int) -> Date {
        let monthStart = startOfMonth(for: date)

        if let movedMonth = self.date(byAdding: .month, value: offset, to: monthStart) {
            print(movedMonth)
            return movedMonth
        }
        return monthStart
    }
}
