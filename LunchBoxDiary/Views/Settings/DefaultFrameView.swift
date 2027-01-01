//
//  DefaultFrameView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/31.
//

import SwiftUI

struct DefaultFrameView: View {
    init() {
        let raw = UserDefaults.standard.string(forKey: StorageKey.defaultFrameTheme) ?? ""
        _carouselTheme = State(initialValue: FrameTheme(rawValue: raw) ?? FrameDefaults.theme)
    }
    
    @AppStorage(StorageKey.defaultFrameTheme) private var defaultFrameTheme = FrameDefaults.theme
    @AppStorage(StorageKey.defaultFrameColor) private var defaultFrameColor = FrameDefaults.colorHex
    @AppStorage(StorageKey.decorationOpacity) private var decorationOpacity = FrameDefaults.decorationOpacity

    @State private var image: UIImage? = UIImage(named: "00_original")
    @State private var showResetAlert: Bool = false
    @State private var carouselTheme: FrameTheme

    private var color: Binding<Color> {
        Binding(
            get: { Color(hex: defaultFrameColor) ?? FrameDefaults.color },
            set: { defaultFrameColor = $0.hexString }
        )
    }

    var body: some View {
        // Form の行は画面の端から内側に置かれ、余白を 0 にしても広がらない。
        // カードを画面の幅いっぱいに使うため、Form をやめて、行の囲みを自分で作っている。
        ScrollView {
            VStack(spacing: 24) {
                VStack(spacing: 4) {
                    FrameCarousel(image: $image, theme: $carouselTheme, color: color.wrappedValue, title: defaultTitle, date: Date())
                    Text(defaultFrameTheme.displayName)
                        .font(.headline.weight(.semibold))
                        .padding(.horizontal, 16)
                    Text(defaultFrameTheme.summary)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                }

                VStack(spacing: 0) {
                    // 余白は、content の中に付ける(下に置いた本物の ColorPicker が、余白まで覆うため)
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
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                    }

                    Divider()
                        .padding(.leading, 16)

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
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(.rect(cornerRadius: 26))
                .padding(.horizontal, 16)

                Button { showResetAlert = true } label: {
                    Text("初期設定に戻す")
                        .padding(.vertical, 12)
                }
            }
            .padding(.bottom, 24)
        }
        .navigationTitle("フレーム")
        .navigationBarTitleDisplayMode(.inline)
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
        .onChange(of: carouselTheme) { defaultFrameTheme = carouselTheme }
        .onChange(of: defaultFrameTheme) { carouselTheme = defaultFrameTheme }
        .environment(\.canRotatePhoto, false)
    }
}
