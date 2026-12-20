//
//  CameraView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/20.
//

import SwiftUI

struct CameraView: View {
    let onCapture: (UIImage) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var camera = CameraModel()
    @State private var capturedImage: UIImage?   // 撮った写真(nilなら、まだ撮っていない)
    @State private var isLandscape = false       // スマホを、横に持っているか
    @State private var isFlashOn = false
    @State private var showGuide = true
    @State private var showUnavailable = false

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            // 撮った後は写真の向き、撮る前は持ち方で、四角を縦長・横長に切り替える
            let photoIsLandscape = capturedImage.map { $0.size.width > $0.size.height } ?? false
            let h = photoIsLandscape ? w * 3 / 4 : w * 4 / 3

            VStack(spacing: 0) {
                topBar
                    .frame(height: 44)
                
                Spacer(minLength: 0)

                // 映像(または撮った写真)と枠は、同じ四角の中に置く
                ZStack {
                    if let capturedImage {
                        Image(uiImage: capturedImage)
                            .resizable()
                            .scaledToFill()
                    } else {
                        CameraPreview(session: camera.session)
                    }
                    CameraGuideOverlay(isGuide: showGuide, isLandscape: capturedImage == nil && isLandscape, animated: capturedImage == nil)
                }
                .frame(width: w, height: h)
                .clipped()
                .animation(.easeInOut(duration: 0.25), value: photoIsLandscape)

                Spacer(minLength: 0)
                
                Group {
                    if let capturedImage {
                        reviewButtons(image: capturedImage)
                    } else {
                        shutterButtons
                    }
                }
                .padding(.bottom, 24)
                .frame(height: 96, alignment: .bottom)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.black)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .alert("カメラを使えません", isPresented: $showUnavailable) {
            Button("閉じる") { dismiss() }
        } message: {
            Text("この端末では、カメラを起動できませんでした")
        }
        .onAppear {
            camera.onCapture = { image in
                capturedImage = image
            }
            camera.onFailure = { showUnavailable = true }
            UIDevice.current.beginGeneratingDeviceOrientationNotifications()
            isLandscape = UIDevice.current.orientation.isLandscape
            camera.start()
        }
        .onDisappear {
            UIDevice.current.endGeneratingDeviceOrientationNotifications()
            camera.stop()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.orientationDidChangeNotification)) { _ in
            let orientation = UIDevice.current.orientation
            if orientation.isLandscape { isLandscape = true }
            else if orientation.isPortrait { isLandscape = false }
        }
    }
    
    // 上のバー: フラッシュ / 枠の表示(撮影後は、場所だけ残して隠す)
    private var topBar: some View {
        HStack {
            Button { isFlashOn.toggle() } label: {
                Image(systemName: isFlashOn ? "bolt.fill" : "bolt.slash.fill")
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("フラッシュ")
            .accessibilityValue(isFlashOn ? "オン" : "オフ")
            
            Spacer()
            
            Button { showGuide.toggle() } label: {
                Image(systemName: "viewfinder")
                    .frame(width: 44, height: 44)
                    .overlay {
                        if !showGuide {
                            Capsule()
                                .frame(width: 28, height: 1.5)
                                .rotationEffect(.degrees(45))
                        }
                    }
            }
            .accessibilityLabel("枠の表示")
            .accessibilityValue(showGuide ? "オン" : "オフ")
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 12)
        .opacity(capturedImage == nil ? 1 : 0)
        .allowsHitTesting(capturedImage == nil)
        .accessibilityHidden(capturedImage != nil)
    }

    // 撮影前: キャンセル / シャッター
    private var shutterButtons: some View {
        ZStack {
            // シャッター、常に中央に配置
            Button { camera.capture(isFlashOn: isFlashOn) } label: {
                Circle()
                    .strokeBorder(.white, lineWidth: 4)
                    .background(Circle().fill(.white).padding(6))
                    .frame(width: 72, height: 72)
            }
            .accessibilityLabel("撮影")

            // キャンセル
            HStack {
                Button("キャンセル") { dismiss() }
                    .foregroundStyle(.white)
                    .frame(minHeight: 44)
                Spacer()
            }
        }
        .padding(.horizontal, 20)
    }

    // 撮影後: 撮り直す / 写真を使用
    private func reviewButtons(image: UIImage) -> some View {
        HStack {
            Button("撮り直す") { capturedImage = nil }
                .foregroundStyle(.white)
                .frame(minWidth: 80, minHeight: 44, alignment: .leading)

            Spacer()

            Button("写真を使用") {
                onCapture(image)
                dismiss()
            }
            .buttonStyle(.borderedProminent)
            .frame(minHeight: 44)
        }
        .padding(.horizontal, 20)
    }
}
