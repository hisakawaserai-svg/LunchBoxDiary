//
//  SupportInfo.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/27.
//

import Foundation

enum SupportInfo {
    static let email = "stampnuki.app@gmail.com"
    static let appID = ""   // ストア公開後に入れる
    static var reviewURL: URL? {
        guard !appID.isEmpty else { return nil }
        return URL(string: "https://apps.apple.com/app/id\(appID)?action=write-review")
    }
    static let privacyPolicyURL: URL? = nil // ページ公開後に入れる
    static let supportURL: URL? = nil // ページ公開後に入れる
}
