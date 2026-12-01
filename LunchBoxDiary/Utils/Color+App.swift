//
//  Color+App.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/11/19.
//

import SwiftUI

extension Color {
    // 16進数の#RRGGBBをColor型に変換する
    init?(hex: String) {
        let cleaned = hex.replacingOccurrences(of: "#", with: "")
        guard cleaned.count == 6, cleaned.allSatisfy(\.isHexDigit), let rgbValue = Int(cleaned, radix: 16) else { return nil }
        
        let red = Double(rgbValue >> 16) / 255
        let green = Double((rgbValue >> 8) & 0xFF) / 255
        let blue = Double(rgbValue & 0xFF) / 255
        self.init(red: red, green: green, blue: blue)
    }
    
    // Color型を16進数の文字列に変換する
    var hexString: String {
        let resolved = self.resolve(in: EnvironmentValues())

        return "#" +
            [resolved.red, resolved.green, resolved.blue].map {
                    let clamped = max(min($0, 1), 0)
                    return String(format: "%02X", Int((clamped * 255).rounded()))
            }.joined()
    }
    
    // 相対輝度を使い、テキストカラーを背景色と被らず、見やすい色(白 or 黒)にする
    var textColor: Color {
        let resolved = self.resolve(in: EnvironmentValues())
        let array = [resolved.red, resolved.green, resolved.blue]
        
        let c_linear = array.map { c in
            c <= 0.03928 ? c / 12.92 : pow(((c + 0.055) / 1.055), 2.4)
        }
        
        let L = 0.2126 * c_linear[0] + 0.7152 * c_linear[1] + 0.0722 * c_linear[2]
        
        if L > 0.35 {
            return Color(hex: "#3A2E2E") ?? .black
        } else {
            return Color(hex: "#FFFFFF") ?? .white
        }
    }
    
    /// otherカラーをratio割合分混ぜる
    func mix(with other: Color, by ratio: Double) -> Color {
        let resolved = self.resolve(in: EnvironmentValues())
        let array = [Double(resolved.red), Double(resolved.green), Double(resolved.blue)]
        
        let otherResolved = other.resolve(in: EnvironmentValues())
        let otherArray = [Double(otherResolved.red), Double(otherResolved.green), Double(otherResolved.blue)]
        
        let remainingRatio = 1 - ratio
        let mixArray = array.indices.map { index in
            return array[index] * remainingRatio + otherArray[index] * ratio
        }

        return Color(
            red: mixArray[0],
            green: mixArray[1],
            blue: mixArray[2]
        )
    }
    
    /// 元の色相と透明度を保ったまま、彩度と明度を変更した新しいColorを返す
    func shade(saturation: CGFloat, brightness: CGFloat) -> Color {
        var hue: CGFloat = 0.0
        var alpha: CGFloat = 1.0
        var originalSaturation: CGFloat = 0
        
        if UIColor(self).getHue(&hue, saturation: &originalSaturation, brightness: nil, alpha: &alpha) {
            return Self(
                hue: hue,
                saturation: originalSaturation < 0.001 ? 0 : saturation,
                brightness: brightness,
                opacity: alpha
            )
        } else {
            return self
        }
    }
}
