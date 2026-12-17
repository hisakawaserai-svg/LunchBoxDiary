//
//  AppAnimation.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/17.
//

import SwiftUI

enum AppAnimation {
    /// 絞り込みを変えたときの、アニメーションの長さ(秒)
    static let filterDuration: Double = 0.2
    /// 絞り込みを変えたときの、アニメーション
    static let filter = Animation.easeInOut(duration: filterDuration)
}
