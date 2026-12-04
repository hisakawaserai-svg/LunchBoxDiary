//
//  UIImage+App.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/11/23.
//

import UIKit

extension UIImage {
    /// 画像を時計回りに90度回転した、新しい画像を返す
    func rotatedClockwise90() -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        // 元画像と同じ倍率にして、解像度が変わらないようにする
        format.scale = self.scale
        
        // 90度回すと縦横が入れ替わるので、キャンバスの幅と高さを逆にする
        let renderer = UIGraphicsImageRenderer(
            size: CGSize(width: self.size.height, height: self.size.width),
            format: format
        )
        return renderer.image { ctx in
            let cgContext = ctx.cgContext
            
            // 原点をキャンバスの中心に移して、中心を軸に回転する
            cgContext.translateBy(x: self.size.height / 2, y: self.size.width / 2)
            cgContext.rotate(by: .pi / 2)
            
            // 画像の中心が原点に来るように、左上にずらして描く
            self.draw(at: CGPoint(
                x: -self.size.width / 2,
                y: -self.size.height / 2
            ))
        }
    }
}
