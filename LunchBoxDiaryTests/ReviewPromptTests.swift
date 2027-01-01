//
//  ReviewPromptTests.swift
//  LunchBoxDiary
//
//  Created by h S. on 2027/01/01.
//

import Testing
@testable import LunchBoxDiary

struct ReviewPromptTests {
    /// 3、10、以降は 30 回ごと(40、70、100…)だけが節目か
    @Test(arguments: [
        (0, false), (2, false), (3, true), (4, false), (9, false),
        (10, true), (11, false), (30, false), (31, false), (40, true),
        (41, false), (70, true), (100, true), (130, true), (160, true)
    ])
    func isMilestoneTests(count: Int, expect: Bool) {
        let result = ReviewPrompt.isMilestone(count)
        #expect(result == expect)
    }
}
