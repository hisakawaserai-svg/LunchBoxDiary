//
//  PhotoCropEditor.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/21.
//

import SwiftUI

/// 写真を動かして、枠に映す場所と大きさを決める画面
struct PhotoCropEditor: View {
    let image: UIImage
    @Binding var crop: PhotoCrop
    
    @Environment(\.dismiss) private var dismiss

    @State private var draft: PhotoCrop            // 操作中の値(完了を押すまで、本物には入れない)
    @State private var dragStart: PhotoCrop?
    @State private var zoomStart: Double?
    @State private var showDiscardAlert: Bool = false
    @State private var baseline: PhotoCrop

    var onDone: (() -> Void)?

    init(image: UIImage, crop: Binding<PhotoCrop>, onDone: (() -> Void)? = nil) {
        self.image = image
        _crop = crop
        _draft = State(initialValue: crop.wrappedValue)
        self.onDone = onDone
        _baseline = State(initialValue: crop.wrappedValue)
    }

    var body: some View {
        GeometryReader { geo in
            let band = CGSize(width: geo.size.width, height: geo.size.width * photoHeight / frameWidth)
            let origin = CGPoint(x: 0, y: (geo.size.height - band.height) / 2)
            let rect = draft.imageRect(imageSize: image.size, in: band)

            ZStack(alignment: .topLeading) {
                Image(uiImage: image)
                    .resizable()
                    .frame(width: rect.width, height: rect.height)
                    .position(x: origin.x + rect.midX, y: origin.y + rect.midY)

                CameraGuideOverlay(isGuide: true)
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .clipped()
            .contentShape(.rect)
            .gesture(dragGesture(band: band).simultaneously(with: magnifyGesture(band: band)))
            .onChange(of: draft.zoom) {
                draft = draft.clamped(imageSize: image.size, in: band)
            }
            .onAppear {
                draft = draft.clamped(imageSize: image.size, in: band)
                baseline = draft
            }
            .overlay(alignment: .topLeading) {
                PhotoMiniMap(image: image, crop: draft, band: band)
                    .foregroundStyle(.white)
                    .padding()
            }
        }
        .safeAreaInset(edge: .bottom) {
            Slider(
                value: $draft.zoom, in: 1...5, step: 0.1,
                label: { Text("拡大の倍率調整") },
                minimumValueLabel: { Image(systemName: "square").font(.caption) },
                maximumValueLabel: { Image(systemName: "square").font(.title2) },
            )
            .padding(.horizontal)
            .padding(.vertical, 12)
            .environment(\.colorScheme, .dark)
            .accessibilityValue(
                "現在の倍率：\(Double(draft.zoom).formatted(.number.precision(.fractionLength(1)).rounded(rule: .towardZero)))"
            )
        }
        .background(Color.black.ignoresSafeArea())
        .alert("変更を破棄しますか？", isPresented: $showDiscardAlert) {
            Button("変更を破棄", role: .destructive) { dismiss() }
            Button("編集を続ける", role: .cancel) { }
        } message: {
            Text("調整した位置と倍率は、元に戻ります。")
        }
        .navigationBarBackButtonHidden()
        .interactiveDismissDisabled()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("キャンセル") {
                    if draft == baseline { dismiss() } else { showDiscardAlert = true }
                }
            }
            ToolbarItem(placement: .principal) {
                Button("リセット") { draft = PhotoCrop() }
                .disabled(draft == PhotoCrop())
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("完了") {
                    crop = draft
                    if let onDone { onDone() } else { dismiss() }
                }
            }
        }
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func dragGesture(band: CGSize) -> some Gesture {
        DragGesture()
            .onChanged { value in
                let start = dragStart ?? draft
                dragStart = start
                let size = draft.imageRect(imageSize: image.size, in: band).size
                guard size.width > 0, size.height > 0 else { return }
                // 指と同じ向きに写真が動く = 映す中心は、逆向きに動く
                draft.x = start.x - value.translation.width / size.width
                draft.y = start.y - value.translation.height / size.height
                draft = draft.clamped(imageSize: image.size, in: band)
            }
            .onEnded { _ in dragStart = nil }
    }

    private func magnifyGesture(band: CGSize) -> some Gesture {
        MagnifyGesture()
            .onChanged { value in
                let start = zoomStart ?? draft.zoom
                zoomStart = start
                draft.zoom = start * value.magnification
                draft = draft.clamped(imageSize: image.size, in: band)
            }
            .onEnded { _ in zoomStart = nil }
    }
}

#Preview {
    @Previewable @State var crop = PhotoCrop()
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    let image = UIGraphicsImageRenderer(size: CGSize(width: 900, height: 1200), format: format).image { context in
        UIColor.systemOrange.setFill()
        context.fill(CGRect(x: 0, y: 0, width: 450, height: 1200))
        UIColor.systemBlue.setFill()
        context.fill(CGRect(x: 0, y: 400, width: 900, height: 400))
        context.fill(CGRect(x: 450, y: 0, width: 450, height: 1200))
    }
    return NavigationStack { PhotoCropEditor(image: image, crop: $crop) }
}
