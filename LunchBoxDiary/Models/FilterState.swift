//
//  FilterState.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/13.
//

import Foundation

/// 絞り込み画面で選んだ条件をまとめたもの。
/// 何も選んでいない項目は「条件なし」として扱う。
struct FilterState: Equatable {
    var whoID: UUID?
    var eventIDs: Set<UUID> = []
    
    var isActive: Bool { whoID != nil || !eventIDs.isEmpty }
    var count: Int { (whoID == nil ? 0 : 1) + eventIDs.count }
    
    /// 人とイベントの両方の条件に合うか
    func matches(_ lunch: LunchBox) -> Bool {
        let matchesWho = whoID == nil || lunch.who?.id == whoID
        let lunchEventIDs = Set((lunch.events ?? []).map(\.id))
        let matchesEvents = eventIDs.isEmpty || eventIDs.isSubset(of: lunchEventIDs)
        return matchesWho && matchesEvents
    }
    
    /// 削除されて存在しなくなった人・イベントを、条件から取り除く
    mutating func removeMissingFilter(whoIDs: Set<UUID>, eventIDs existingEventIDs: Set<UUID>) {
        if let id = whoID, !whoIDs.contains(id) {
            whoID = nil
        }
        eventIDs.formIntersection(existingEventIDs)
    }
}
