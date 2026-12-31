//
//  DefaultFrameView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/31.
//

import SwiftUI

struct DefaultFrameView: View {
    @AppStorage(StorageKey.defaultFrameTheme) private var defaultFrameTheme = FrameDefaults.theme
    @AppStorage(StorageKey.defaultFrameColor) private var defaultFrameColor = FrameDefaults.colorHex
    @AppStorage(StorageKey.decorationOpacity) private var decorationOpacity = FrameDefaults.decorationOpacity
    
    @State private var image: UIImage? = UIImage(named: "00_original")
    @State private var showResetAlert: Bool = false
    
    private var color: Binding<Color> {
        Binding(
            get: { Color(hex: defaultFrameColor) ?? FrameDefaults.color },
            set: { defaultFrameColor = $0.hexString }
        )
    }
    
    var body: some View {
        VStack(spacing: 8) {
            FrameCarousel(image: $image, theme: $defaultFrameTheme, color: color.wrappedValue, title: defaultTitle, date: Date())
            Text(defaultFrameTheme.displayName).font(.headline.weight(.semibold))
            Text(defaultFrameTheme.summary)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            
            Form {
                Section {
                    FullRowPicker(
                        picker: {
                            ColorPicker("", selection: color, supportsOpacity: false)
                                .accessibilityLabel("標準の色")
                        }
                    ) {
                        LabeledContent {
                            Circle().fill(color.wrappedValue)
                                .frame(width: 28, height: 28)
                                .overlay { Circle().stroke(.secondary) }
                        } label: {
                            Label("標準の色", systemImage: "paintpalette")
                                .foregroundStyle(.primary)
                        }
                    }
                    
                    VStack {
                        LabeledContent {
                            Text(decorationOpacity, format: .percent.precision(.fractionLength(0)))
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                        } label: {
                            Label("飾りの濃さ", systemImage: "circle.lefthalf.striped.horizontal")
                                .foregroundStyle(.primary)
                        }
                        Slider(
                            value: $decorationOpacity,
                            in: 0...1,
                            step: 0.1,
                            label: { Text("飾りの濃さ") }
                        )
                    }
                }
            }
            Button { showResetAlert = true } label: {
                Text("初期設定に戻す")
            }
        }
        .navigationTitle("フレーム")
        .navigationBarTitleDisplayMode(.inline)
        .frame(maxHeight: .infinity, alignment: .top)
        .background {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
        }
        .alert("初期設定に戻しますか？", isPresented: $showResetAlert) {
            Button("キャンセル", role: .cancel) {}
            Button("OK", role: .destructive) {
                defaultFrameTheme = FrameDefaults.theme
                defaultFrameColor = FrameDefaults.colorHex
                decorationOpacity = FrameDefaults.decorationOpacity
            }
        }
        .environment(\.canRotatePhoto, false)
    }
}
