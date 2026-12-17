//
//  MonthSection.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/15.
//

import Foundation

struct MonthSection: Identifiable {
    let month: Date
    let lunches: [LunchBox]
    var id: Date { month }
    
    static func make(from lunches: [LunchBox]) -> [MonthSection] {
        Dictionary(grouping: lunches) { Calendar.app.startOfMonth(for: $0.date) }
            .sorted { $0.key < $1.key }
            .map { MonthSection(month: $0.key, lunches: $0.value) }
    }
}
