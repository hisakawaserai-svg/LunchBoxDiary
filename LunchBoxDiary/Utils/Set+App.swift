//
//  Set+App.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/12.
//

extension Set {
    /// 値が含まれていたら消す、なければ追加する
    mutating func toggle(_ element: Element) {
        if contains(element) {
            remove(element)
        } else {
            insert(element)
        }
    }
}
