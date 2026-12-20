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
    // 持ち方から正しい角度を教えてくれる部品
    private var rotationCoordinator: AVCaptureDevice.RotationCoordinator?

    var onCapture: (@MainActor (UIImage) -> Void)?    // 撮れたら呼ぶ
    var onFailure: (@MainActor () -> Void)?           // カメラを準備できなかったら呼ぶ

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
              session.canAddOutput(output) else {
            let callback = onFailure
            Task { @MainActor in callback?() }
            return
        }

        session.addInput(input)
        session.addOutput(output)
        rotationCoordinator = AVCaptureDevice.RotationCoordinator(device: device, previewLayer: nil)
        isConfigured = true
    }

    func capture(isFlashOn: Bool) {
        queue.async {
            // カメラとつながっていなければ、何もしない(シミュレータや、準備中の対策)
            guard let connection = self.output.connection(with: .video),
                    connection.isActive, connection.isEnabled else { return }

            let angle = self.rotationCoordinator?.videoRotationAngleForHorizonLevelCapture ?? 90
            if connection.isVideoRotationAngleSupported(angle) {
                connection.videoRotationAngle = angle   // 持ち方に合った角度で撮る
            }
            let settings = AVCapturePhotoSettings()
            if self.output.supportedFlashModes.contains(.on) {
                settings.flashMode = isFlashOn ? .on : .off
            }
            self.output.capturePhoto(with: settings, delegate: self)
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
