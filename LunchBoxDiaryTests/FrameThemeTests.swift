//
//  FrameThemeTests.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/23.
//

import SwiftUI
import Testing
@testable import LunchBoxDiary

struct FrameThemeTests {
    // FrameTheme.baseColorが、テーマごとの期待どおりの色を返すか
    @Test(arguments: [
        (FrameTheme.def, "#F6C177", "#F6C177"),
        (FrameTheme.garland, "#4A6FA5", "#4A6FA5"),
        (FrameTheme.film, "#0AA10F", "#0AA10F"),
        (FrameTheme.watercolor, "#F6C177", "#FEF9F1"),
        (FrameTheme.watercolor, "#010101", "#E6E6E6"),
        (FrameTheme.stripe, "#010101", "#808080")
    ] as [(FrameTheme, String, String)])
    func baseColorTests(theme: FrameTheme, color: String, expect: String) {
        let result = theme.baseColor(for: Color(hex: color) ?? .clear)
        #expect(result.hexString == expect)
    }
}
