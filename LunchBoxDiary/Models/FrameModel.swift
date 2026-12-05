//
//  FrameModel.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/01.
//

import Foundation

nonisolated struct Frame: Codable {
    var theme: FrameTheme
    var color: String
}

nonisolated enum FrameTheme: String, Codable, CaseIterable {
    /// 初期のテーマ。単色のシンプルな枠 → DefFrameView
    case def
    /// ガーランド。旗の飾り。タイトルは左、日付は右 → GarlandFrameView
    case garland
    /// フィルム。左右に穴のあいた帯。タイトルと日付は中央 → FilmFrameView
    case film
    /// 水彩。白い紙に丸の飾り(丸の色は、選んだ色の色相から)。タイトルと日付は中央 → WatercolorFrameView
    case watercolor
    ///  ストライプ。上下の縁に縞模様の帯。タイトルは左、日付は右(筆記体) → StripeFrameView
    case stripe
}
