//
//  Sequence+App.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/30.
//

import Foundation

protocol Named {
    var name: String { get }
}

extension Who: Named {}
extension Event: Named {}

extension Sequence where Element: Named {
    func sortedByName() -> [Element] {
        self.sorted {
            $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
    }
}
