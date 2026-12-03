//
//  Array+AppTests.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/03.
//

import Foundation
import Testing
@testable import LunchBoxDiary

struct ArrayTests {
    func makeLunch(_ title: String, date: Date) -> LunchBox {
        return LunchBox(title: title, image: Data(), thumbnail: Data(), date: date, memo: nil, events: nil, who: nil, frame: Frame(theme: .def, color: "#FFFFFF"))
    }
    
    // 日が古い順、日が同じならタイトル順にソートされるか
    @Test(arguments: [
        (["お弁当1", "お弁当2", "お弁当3"], [1, 2, 3], ["お弁当1", "お弁当2", "お弁当3"]),
        (["お弁当3", "お弁当1", "お弁当2"], [1, 1, 1], ["お弁当1", "お弁当2", "お弁当3"]),
        (["お弁当3", "お弁当1", "お弁当2"], [3, 1, 1], ["お弁当1", "お弁当2", "お弁当3"]),
        (["お弁当1", "お弁当3"], [3, 1], ["お弁当3", "お弁当1"])
    ])
    func sortTest(titles: [String], days: [Int], expect: [String]) {
        let dates = days.map { DateTests().makeDate(day: $0) }
        let lunches = zip(titles, dates).map { title, date in
            makeLunch(title, date: date)
        }
        
        #expect(lunches.getLunchDays().flatMap(\.lunches).map {$0.title} == expect )
    }
}
