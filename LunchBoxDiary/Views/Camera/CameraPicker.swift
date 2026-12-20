//
//  CameraPicker.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/18.
//

import SwiftUI
import UIKit

struct CameraPicker: UIViewControllerRepresentable {
    // 撮影した画像を SwiftUI 側から利用するため
    let onCapture: (UIImage) -> Void
    // カメラ画面を閉じるための環境変数
    @Environment(\.dismiss) private var dismiss

    // 1. UIKit のデリゲート（撮影完了など）を処理する Coordinator を作成
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    // 2. カメラのビューコントローラを作成・初期設定
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera // カメラを起動する指定
        picker.delegate = context.coordinator // 通知先を Coordinator に設定
        return picker
    }

    // 3. SwiftUI からの状態更新（今回は特別な更新は不要）
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    // Coordinator クラス
    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: CameraPicker

        init(_ parent: CameraPicker) {
            self.parent = parent
        }

        // 撮影が完了したときに呼ばれる
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.onCapture(image)
            }
            parent.dismiss()
        }

        // キャンセルされたときに呼ばれる
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
