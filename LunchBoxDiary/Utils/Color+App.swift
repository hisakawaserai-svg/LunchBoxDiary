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
    
    /// 明るい色かどうかを相対輝度で計算
    var isLight: Bool {
        let resolved = self.resolve(in: EnvironmentValues())
        let linear = [resolved.red, resolved.green, resolved.blue].map { c in
            c <= 0.03928 ? c / 12.92 : pow(((c + 0.055) / 1.055), 2.4)
        }
        
        let luminance = 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2]
        return luminance > 0.35
    }
    
    /// 相対輝度を使い、テキストカラーを背景色と被らず、見やすい色(白 or 黒)にする
    var textColor: Color {
        isLight ? Color(hex: "#3A2E2E") ?? .black : .white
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
    
    /// フレームの背景に使うグラデーションを返す
    func softGradient(
        lightBy: Double = 0.4,
        deepBy:  Double = 0.08,
        midAt:   Double = 0.8,
        tilt:    Double = 0.1,
        strength: Double = 1
    ) -> LinearGradient {
        let light = self.mix(with: .white, by: lightBy * strength)
        let deep = self.mix(with: .black, by: deepBy * strength)
        return LinearGradient(
            stops: [
                .init(color: light, location: 0),
                .init(color: self, location: midAt),
                .init(color: deep, location: 1),
            ],
            startPoint: UnitPoint(x: 0.5 - tilt, y: 0),
            endPoint: UnitPoint(x: 0.5 + tilt, y: 1)
        )
    }
}
