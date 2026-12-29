//
//  NameCheckResult.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/11/18.
//

import Foundation

nonisolated enum NameCheckResult {
    case empty, duplicate, tooLong, ok
    
    /// 空・重複を、判定して、結果を返す
    static func checkName(_ trimmed: String, existing: [String]) -> NameCheckResult {
        if trimmed.isEmpty { return .empty }
        if existing.contains(trimmed) { return .duplicate }
        if validChar(trimmed) > nameMaxLength { return .tooLong }
        
        return .ok
    }
    
    var message: String? {
        switch self {
        case .empty: return "名前を入力してください"
        case .duplicate: return "すでに存在する名前です"
        case .tooLong: return "名前が長すぎます"
        case .ok: return nil
        }
    }
}

nonisolated let nameMaxLength: Int = 24
