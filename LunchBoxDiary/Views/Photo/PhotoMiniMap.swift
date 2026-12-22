//
//  PhotoMiniMap.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/21.
//

import SwiftUI

struct PhotoMiniMap: View {
    let image: UIImage
    let crop: PhotoCrop
    let band: CGSize
    
    private let longSide: CGFloat = 90
    
    private var mapSize: CGSize {
        let rate = longSide / max(image.size.width, image.size.height)
        let width = image.size.width * rate
        let height = image.size.height * rate
        
        return CGSize(width: width, height: height)
    }
    
    /// 現在表示している範囲
    private var window: CGRect {
        let rect = crop.imageRect(imageSize: image.size, in: band)
        guard rect.width > 0, rect.height > 0 else { return .zero }
        
        let width = band.width / rect.width
        let x = crop.x - width / 2
        
        let height = band.height / rect.height
        let y = crop.y - height / 2
        
        return CGRect(x: x, y: y, width: width, height: height)
    }
    
    var body: some View {
        Image(uiImage: image)
            .resizable()
            .frame(width: mapSize.width, height: mapSize.height)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(.primary, lineWidth: 1)
            }
    }
}
