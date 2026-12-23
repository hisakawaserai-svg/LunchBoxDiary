//
//  FrameModel.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/01.
//

import SwiftUI

nonisolated struct Frame: Codable {
    var theme: FrameTheme
    var color: String
}

enum FrameTheme: String, Codable, CaseIterable {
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
    
    /// テーマごとにグラデーション背景を定義
    func background(for color: Color) -> AnyShapeStyle {
        switch self {
        case .def:
            return AnyShapeStyle(color.softGradient())
        case .garland:
            return AnyShapeStyle(color.softGradient(lightBy: 0.35, deepBy: 0.12, midAt: 0.55, tilt: 0.15))
        case .film:
            return AnyShapeStyle(color.softGradient(lightBy: 0.4, deepBy: 0.14, midAt: 0.6))
        case .watercolor:
            let light = color.mix(with: .white, by: 0.9)
            return AnyShapeStyle(light.softGradient())
        case .stripe:
            let paper = color.mix(with: .white, by: 0.5)
            return AnyShapeStyle(paper.softGradient())
        }
    }
}
