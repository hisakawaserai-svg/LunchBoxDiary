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

nonisolated enum FrameTheme: String, Codable, CaseIterable {
    /// 初期のテーマ。シンプルな枠 → DefFrameView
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

extension FrameTheme {
    /// テーマごとの名前
    var displayName: String {
        switch self {
        case .def: "標準"
        case .garland: "ガーランド"
        case .film: "フィルム"
        case .watercolor: "水彩"
        case .stripe: "ストライプ"
        }
    }
    
    /// テーマごとの、短い説明
    var summary: String {
        switch self {
        case .def: "シンプルなグラデーションの枠"
        case .garland: "上部に並ぶ旗の飾り"
        case .film: "左右に並ぶフィルムの穴"
        case .watercolor: "白い紙と水彩の丸い模様"
        case .stripe: "上下の縁のしま模様"
        }
    }
    
    /// テーマごとにグラデーション背景を定義
    func background(for color: Color, strength: Double = 1) -> AnyShapeStyle {
        switch self {
        case .def:
            return AnyShapeStyle(color.softGradient(strength: strength))
        case .garland:
            return AnyShapeStyle(color.softGradient(lightBy: 0.35, deepBy: 0.12, midAt: 0.55, tilt: 0.15, strength: strength))
        case .film:
            return AnyShapeStyle(color.softGradient(lightBy: 0.4, deepBy: 0.14, midAt: 0.6, strength: strength))
        case .watercolor:
            let light = FrameTheme.watercolor.baseColor(for: color)
            return AnyShapeStyle(light.softGradient(strength: strength))
        case .stripe:
            let paper = FrameTheme.stripe.baseColor(for: color)
            return AnyShapeStyle(paper.softGradient(strength: strength))
        }
    }
    
    func baseColor(for color: Color) -> Color {
        switch self {
        case .def, .garland, .film: return color
        case .watercolor: return color.mix(with: .white, by: 0.9)
        case .stripe: return color.mix(with: .white, by: 0.5)
        }
    }
}
