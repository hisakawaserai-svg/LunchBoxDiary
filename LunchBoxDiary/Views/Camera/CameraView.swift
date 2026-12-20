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

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width

            VStack(spacing: 0) {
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
                    CameraGuideOverlay()
                }
                .frame(width: w, height: w * 4 / 3)
                .clipped()

                Spacer(minLength: 0)

                if let capturedImage {
                    reviewButtons(image: capturedImage)
                } else {
                    shutterButtons
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.black)
        }
        .onAppear {
            camera.onCapture = { image in
                capturedImage = image
            }
            camera.start()
        }
        .onDisappear { camera.stop() }
    }

    // 撮影前: キャンセル / シャッター
    private var shutterButtons: some View {
        HStack {
            Button("キャンセル") { dismiss() }
                .foregroundStyle(.white)
                .frame(minWidth: 80, minHeight: 44, alignment: .leading)

            Spacer()

            Button { camera.capture() } label: {
                Circle()
                    .strokeBorder(.white, lineWidth: 4)
                    .background(Circle().fill(.white).padding(6))
                    .frame(width: 72, height: 72)
            }
            .accessibilityLabel("撮影")

            Spacer()

            Color.clear.frame(width: 80, height: 44)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 24)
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
        .padding(.bottom, 24)
        .frame(height: 96)
    }
}
