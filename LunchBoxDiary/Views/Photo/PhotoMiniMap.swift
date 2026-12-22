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
    
    @State private var isVisible = false
    @State private var hideTask: Task<Void, Never>?
    
    private let longSide: CGFloat = 90
    /// PhotoMiniMapのサイズ（pt）
    private var mapSize: CGSize {
        let rate = longSide / max(image.size.width, image.size.height)
        let width = image.size.width * rate
        let height = image.size.height * rate
        
        return CGSize(width: width, height: height)
    }
    
    /// 現在表示している範囲（割合 0〜1）
    private var windowRatio: CGRect {
        let rect = crop.imageRect(imageSize: image.size, in: band)
        guard rect.width > 0, rect.height > 0 else { return .zero }
        
        let width = band.width / rect.width
        let x = crop.x - width / 2
        
        let height = band.height / rect.height
        let y = crop.y - height / 2
        
        return CGRect(x: x, y: y, width: width, height: height)
    }
    
    /// 地図の中の pt
    private var windowInMap: CGRect {
        CGRect(
            x: windowRatio.minX * mapSize.width,
            y: windowRatio.minY * mapSize.height,
            width: windowRatio.width * mapSize.width,
            height: windowRatio.height * mapSize.height
        )
    }
    
    private func transparentTask() {
        hideTask?.cancel()
        
        hideTask = Task {
            do {
                withAnimation(.easeIn(duration: 0.1)) { isVisible = true }
                
                try? await Task.sleep(for: .seconds(1.5))
                guard !Task.isCancelled else { return }
                
                withAnimation(.easeOut(duration: 0.6)) { isVisible = false }
            }
        }
    }
    
    var body: some View {
        Image(uiImage: image)
            .resizable()
            .frame(width: mapSize.width, height: mapSize.height)
            // 黒いマスク
            .overlay {
                Path { path in
                    path.addRoundedRect(
                        in: CGRect(x: 0, y:0, width: mapSize.width, height: mapSize.height),
                        cornerSize: CGSize(width: 8, height: 8)
                    )
                    path.addRect(windowInMap)
                }
                .fill(.black.opacity(0.5), style: FillStyle(eoFill: true))
            }
            // 枠（ハイライト）
            .overlay {
                Rectangle()
                    .stroke(.white, lineWidth: 1.5)
                    .frame(width: windowInMap.width, height: windowInMap.height)
                    .position(x: windowInMap.midX, y: windowInMap.midY)
            }
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(.white.opacity(0.85), lineWidth: 1.5)
            }
            .opacity(isVisible ? 1 : 0)
            .onChange(of: crop) {
                transparentTask()
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
