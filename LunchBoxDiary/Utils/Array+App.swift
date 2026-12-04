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
