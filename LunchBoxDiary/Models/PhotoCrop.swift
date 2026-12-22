//
//  PhotoCrop.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/21.
//

import Foundation
import CoreGraphics

struct PhotoCrop: Codable, Equatable {
    var x: Double = 0.5
    var y: Double = 0.5
    var zoom: Double = 1.0  // 倍率
    
    /// 窓(枠の写真部分)の中での、写真全体の位置と大きさ
    func imageRect(imageSize: CGSize, in window: CGSize) -> CGRect {
        guard imageSize.width > 0, imageSize.height > 0 else { return .zero }

        // 窓をちょうど埋める大きさ(いまの scaledToFill と同じ)× 倍率
        let fill = max(window.width / imageSize.width, window.height / imageSize.height)
        let scale = fill * max(zoom, 1)
        let size = CGSize(width: imageSize.width * scale, height: imageSize.height * scale)

        // 映したい中心(x, y)が、窓の真ん中に来る位置
        var originX = window.width / 2 - x * size.width
        var originY = window.height / 2 - y * size.height

        // 窓の中に、写真の外側が見えないように、はみ出しを止める
        originX = min(0, max(window.width - size.width, originX))
        originY = min(0, max(window.height - size.height, originY))

        return CGRect(origin: CGPoint(x: originX, y: originY), size: size)
    }
    
    /// 窓が写真の外に出ない範囲に、中心と倍率を収める
    func clamped(imageSize: CGSize, in window: CGSize, maxZoom: Double = 5) -> PhotoCrop {
        var result = self
        result.zoom = min(max(zoom, 1), maxZoom)

        let rect = result.imageRect(imageSize: imageSize, in: window)
        guard rect.width > 0, rect.height > 0 else { return result }

        // 窓が、写真の横・縦の「何割」を占めるか(の半分)
        let halfW = window.width / rect.width / 2
        let halfH = window.height / rect.height / 2
        result.x = min(max(result.x, halfW), 1 - halfW)
        result.y = min(max(result.y, halfH), 1 - halfH)
        return result
    }
    
    /// 時計回りに90度、中心位置を回転させる
    func rotatedClockwise() -> PhotoCrop {
        let x = 1 - self.y
        let y = self.x
        
        return PhotoCrop(x: x, y: y, zoom: self.zoom)
    }
}
