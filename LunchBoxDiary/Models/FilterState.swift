//
//  FilterState.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/13.
//

import Foundation

/// 絞り込み画面で選んだ条件をまとめたもの。
/// 何も選んでいない項目は「条件なし」として扱う。
struct FilterState {
    var whoID: UUID?
    var eventIDs: Set<UUID> = []
    
    var isActive: Bool { whoID != nil || !eventIDs.isEmpty }
    var count: Int { (whoID == nil ? 0 : 1) + eventIDs.count }
    
    /// 人とイベントの両方の条件に合うか(イベントは、どれか1つ含めばよい)
    func matches(_ lunch: LunchBox) -> Bool {
        let matchesWho = whoID == nil || lunch.who?.id == whoID
        let matchesEvents = eventIDs.isEmpty || (lunch.events ?? []).contains { eventIDs.contains($0.id) }
        return matchesWho && matchesEvents
    }
}
