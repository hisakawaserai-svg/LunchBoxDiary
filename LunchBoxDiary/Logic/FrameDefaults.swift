//
//  FrameDefaults.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/31.
//

import SwiftUI

enum FrameDefaults {
    static let theme: FrameTheme = .def
    static let colorHex = "#FF2D55"
    static let decorationOpacity: Double = 0.7
    
    /// 初期の色。16進数から作れなかったときの保険に `.pink`
    static let color: Color = Color(hex: colorHex) ?? .pink
}
