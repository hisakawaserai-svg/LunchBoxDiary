//
//  PhotoSourceSheet.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/17.
//

import SwiftUI
import PhotosUI
import AVFoundation

struct PhotoSourceSheet: View {
    @Binding var uiImage: UIImage?
    let screenWidthPt: CGFloat
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.displayScale) private var scale  // 1ポイントあたりのpx数
    @Environment(\.openURL) private var openURL
    
    @State private var selectedImage: PhotosPickerItem?
    @State private var showCamera: Bool = false
    @State private var photoAlert: PhotoAlert?
    @State private var capturedImage: UIImage?
    @State private var showPicker = false
    
    private var isPhotoAlertShown: Binding<Bool> {
        Binding(
            get: { photoAlert != nil },
            set: { if !$0 { photoAlert = nil } }
        )
    }
    
    /// Data を縮小して、uiImage に入れて、シートを閉じる
    private func applyImage(_ data: Data) {
        do {
            let resized = try shrinkAndComp(data, px: screenWidthPx(scale: scale, pt: screenWidthPt))
            uiImage = UIImage(data: resized)
            dismiss()
        } catch let error as ImageResizeError {
            photoAlert = .image(.resize(error))
        } catch {
            photoAlert = .image(.loadFailed)
        }
    }
    
    /// 状態を見て、カメラを開くか、アラートを出すかを決める
    private func checkCameraAndOpen() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .notDetermined: // 初回起動時など、まだ許可ダイアログを出していない状態
            Task {
                let granted = await AVCaptureDevice.requestAccess(for: .video)
                if granted {
                    showCamera = true
                }
            }
        case .authorized: // 許可済み
            showCamera = true
        case .denied:   // 拒否済み
            photoAlert = .cameraDenied
        case .restricted:   // カメラが制限されている
            photoAlert = .cameraRestricted
        @unknown default:
            photoAlert = .cameraRestricted
        }
    }
    
    private enum PhotoAlert {
        case image(ImageError)
        case cameraDenied
        case cameraRestricted
        
        var title: String {
            switch self {
            case .image(_): "エラー"
            case .cameraDenied, .cameraRestricted: "カメラを使えません"
            }
        }
        
        var message: String {
            switch self {
            case .image(let image): image.message
            case .cameraDenied: "「設定」でカメラを許可すると、写真を撮れます"
            case .cameraRestricted: "この端末では、カメラの使用が制限されています"
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    Button { checkCameraAndOpen() } label: {
                        VStack(spacing: 8) {
                            Image(systemName: "camera")
                                .font(.system(size: 30))
                                .foregroundStyle(Color.accentColor)
                            Text("写真を撮る")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.primary)
                        }
                        .frame(maxWidth: .infinity, minHeight: 104)
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
                    }
                    .contentShape(.rect)
                    .disabled(!UIImagePickerController.isSourceTypeAvailable(.camera))
                    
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
                
                Text("写真は、あとから変更できます")
                    .font(.footnote)
                    .foregroundStyle(.primary.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.top, 16)
            }
            .navigationTitle("写真を追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                        .accessibilityLabel("閉じる")
                }
            }
            .onChange(of: selectedImage) {
                Task {
                    do {
                        guard let data = try await selectedImage?.loadTransferable(type: Data.self) else { return }
                        applyImage(data)
                    } catch {
                        photoAlert = .image(.loadFailed)
                    }
                }
            }
            .fullScreenCover(isPresented: $showCamera, onDismiss: {
                guard let image = capturedImage else { return }
                capturedImage = nil
                guard let data = image.jpegData(compressionQuality: 1) else { photoAlert = .image(.loadFailed); return }
                applyImage(data)
            }) {
                CameraPicker { image in
                    capturedImage = image
                }
                .ignoresSafeArea()
            }
            .alert(photoAlert?.title ?? "", isPresented: isPhotoAlertShown, presenting: photoAlert) { alert in
                if case .cameraDenied = alert {
                    Button("設定を開く") {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            openURL(url)
                        }
                    }
                    .keyboardShortcut(.defaultAction)
                }
                
                switch alert {
                case .cameraDenied, .cameraRestricted:
                    Button("アルバムから選ぶ") { showPicker = true }
                case .image:
                    EmptyView()
                }
                
                Button("閉じる", role: .cancel) {}
            } message: { alert in
                Text(alert.message)
            }
            .photosPicker(isPresented: $showPicker, selection: $selectedImage, matching: .images)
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
