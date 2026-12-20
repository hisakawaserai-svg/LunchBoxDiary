//
//  CameraModel.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/20.
//

import AVFoundation
import UIKit

nonisolated final class CameraModel: NSObject, AVCapturePhotoCaptureDelegate, @unchecked Sendable {
    let session = AVCaptureSession()                 // カメラ本体
    private let output = AVCapturePhotoOutput()      // 撮影の出口
    private let queue = DispatchQueue(label: "CameraModel.session")  // 裏の作業場
    private var isConfigured = false

    var onCapture: (@MainActor (UIImage) -> Void)?    // 撮れたら呼ぶ

    func start() {
        queue.async {
            if !self.isConfigured { self.configure() }
            self.session.startRunning()
        }
    }

    func stop() {
        queue.async {
            self.session.stopRunning()
        }
    }

    private func configure() {
        session.beginConfiguration()
        defer { session.commitConfiguration() }

        session.sessionPreset = .photo

        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input),
              session.canAddOutput(output) else { return }

        session.addInput(input)
        session.addOutput(output)
        isConfigured = true
    }

    func capture() {
        queue.async {
            if let connection = self.output.connection(with: .video),
               connection.isVideoRotationAngleSupported(90) {
                connection.videoRotationAngle = 90   // 縦向きで撮る
            }
            self.output.capturePhoto(with: AVCapturePhotoSettings(), delegate: self)
        }
    }

    func photoOutput(_ output: AVCapturePhotoOutput,
                     didFinishProcessingPhoto photo: AVCapturePhoto,
                     error: Error?) {
        guard error == nil,
              let data = photo.fileDataRepresentation(),
              let image = UIImage(data: data) else { return }
        let callback = onCapture
        Task { @MainActor in callback?(image) }
    }
}
