//
//  PhotoSourceSheet.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/17.
//

import SwiftUI
import PhotosUI

struct PhotoSourceSheet: View {
    @Binding var uiImage: UIImage?
    let screenWidthPt: CGFloat
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.displayScale) private var scale  // 1ポイントあたりのpx数
    
    @State private var selectedImage: PhotosPickerItem?
    @State private var imageAlert: ImageError?
    
    private var isAlertShow: Binding<Bool> {
        Binding(
            get: { imageAlert != nil },
            set: { if !$0 { imageAlert = nil } }
        )
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    PhotosPicker(selection: $selectedImage, matching: .images) {
                        VStack(spacing: 8) {
                            Image(systemName: "photo")
                                .font(.system(size: 30))
                                .foregroundStyle(Color.accentColor)
                            Text("アルバムから選ぶ")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.primary)
                        }
                        .frame(maxWidth: .infinity, minHeight: 104)
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
                    }
                    .contentShape(.rect)
                }
                .padding(.horizontal, 16)
            }
            .navigationTitle("写真を追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                }
            }
            .onChange(of: selectedImage) {
                Task {
                    do {
                        guard let data = try await selectedImage?.loadTransferable(type: Data.self) else { return }
                        let resized = try shrinkAndComp(data, px: screenWidthPx(scale: scale, pt: screenWidthPt))
                        uiImage = UIImage(data: resized)
                        dismiss()
                    } catch let error as ImageResizeError {
                        imageAlert = .resize(error)
                    } catch {
                        imageAlert = .loadFailed
                    }
                }
            }
            .alert("エラー", isPresented: isAlertShow) {
                Button("閉じる", role: .cancel) {}
            } message: {
                Text(imageAlert?.message ?? "")
            }
        }
    }
}

enum ImageError: Error {
    case resize(ImageResizeError)
    case loadFailed
    
    var message: String {
        switch self {
        case .resize(.notImage), .loadFailed:
            return "写真を読み込めませんでした"
        case .resize(.shrinkSize), .resize(.cantShrink), .resize(.cantCompre):
            return "うまく処理できませんでした"
        }
    }
}

#Preview {
    @Previewable @State var uiImage: UIImage?
    PhotoSourceSheet(uiImage: $uiImage, screenWidthPt: 1200)
}
