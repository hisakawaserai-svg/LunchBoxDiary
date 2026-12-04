//
//  Date+AppTests.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/11/24.
//

import Foundation
import Testing
@testable import LunchBoxDiary

struct DateTests {
    func makeDate(year: Int = 2026, month: Int = 1, day: Int = 1) -> Date {
        var comp = DateComponents()
        comp.year = year
        comp.month = month
        comp.day = day
        
        if let date = Calendar.app.date(from: comp) {
            return date
        }
        return Date()
    }
    
    // DateStyleで指定したdisplayDateが帰ってきているかどうか
    @Test(arguments: [
        (.dot, "2026.01.01"),
        (.slash, "2026/01/01"),
        (.kanji, "2026年1月1日")
    ] as [(DateStyle, String)])
    func displayDateTests(style: DateStyle, expect: String) {
        let date = makeDate().displayDate(style)
        #expect(date == expect)
    }
    
    // monthDayWeekday が、月日と曜日の文字列を返すか
    @Test(arguments: [
        (1, 1, "1月1日(木)"),
        (1, 4, "1月4日(日)"),
        (12, 2, "12月2日(水)")
    ])
    func monthDayWeekdayTests(month: Int, day: Int, expect: String) {
        let date = makeDate(month: month, day: day)
        #expect(date.monthDayWeekday == expect)
    }
}
