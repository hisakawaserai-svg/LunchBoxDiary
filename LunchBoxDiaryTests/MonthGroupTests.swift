//
//  MonthGroupTests.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/06.
//

import Foundation
import Testing
@testable import LunchBoxDiary

struct MonthGroupTests {
    // MonthGroup.makeが、42マスになり、日付の数が合うことの確認
    @Test(arguments: [
        (2026, 2, 28),
        (2026, 12, 31),
        (2026, 5, 31),
        (2026, 8, 31)
    ])
    func makeFillsTo42Cells(year: Int, month: Int, days: Int) {
        let date = DateTests().makeDate(year: year, month: month)
        let cells = MonthGroup.make(date)
        
        #expect(cells.cells.count == 42)
        #expect(cells.cells.filter { $0.date != nil }.count == days)
    }
}
