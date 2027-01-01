//
//  ReviewPrompt.swift
//  LunchBoxDiary
//
//  Created by h S. on 2027/01/01.
//

enum ReviewPrompt {
    /// 節目か(3、10、そのあとは 30 回ごと: 40、70、100…)
    static func isMilestone(_ count: Int) -> Bool {
        count == 3 || count == 10 || (count > 10 && (count - 10) % 30 == 0)
    }
}
