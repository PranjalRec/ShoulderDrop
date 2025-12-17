//
//  CameraManager.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 17/12/25.
//

import Foundation
import AVFoundation
import UIKit

// MARK: - Delegate
protocol CameraManagerDelegate: AnyObject {
    func didCapturePhoto(_ image: UIImage)
}

// MARK: - Camera Manager
final class CameraManager: NSObject {

    // MARK: - Properties
    private let session = AVCaptureSession()
    private let sessionQueue = DispatchQueue(label: "camera.session.queue")

    private let photoOutput = AVCapturePhotoOutput()

    weak var delegate: CameraManagerDelegate?

    // MARK: - Public API

    func getSession() -> AVCaptureSession {
        session
    }

    func configure() {
        sessionQueue.async { [weak self] in
            guard let self else { return }

            switch AVCaptureDevice.authorizationStatus(for: .video) {

            case .authorized:
                self.setupSession()

            case .notDetermined:
                AVCaptureDevice.requestAccess(for: .video) { granted in
                    if granted {
                        self.sessionQueue.async {
                            self.setupSession()
                        }
                    }
                }

            default:
                print("Camera permission denied")
            }
        }
    }

    func start() {
        sessionQueue.async {
            guard !self.session.isRunning else { return }
            self.session.startRunning()
        }
    }

    func stop() {
        sessionQueue.async {
            guard self.session.isRunning else { return }
            self.session.stopRunning()
        }
    }

    func takePhoto() {
        let settings = AVCapturePhotoSettings()
        settings.flashMode = .off
        photoOutput.capturePhoto(with: settings, delegate: self)
    }

    // MARK: - Private Setup

    private func setupSession() {

        guard session.inputs.isEmpty else { return }

        session.beginConfiguration()
        session.sessionPreset = .photo

        guard let camera = AVCaptureDevice.default(
            .builtInWideAngleCamera,
            for: .video,
            position: .back
        ) else {
            session.commitConfiguration()
            return
        }

        do {
            let input = try AVCaptureDeviceInput(device: camera)

            if session.canAddInput(input) {
                session.addInput(input)
            }

            if session.canAddOutput(photoOutput) {
                session.addOutput(photoOutput)
                photoOutput.isHighResolutionCaptureEnabled = true
            }

        } catch {
            print("Camera setup failed:", error)
        }

        session.commitConfiguration()
    }
}

// MARK: - AVCapturePhotoCaptureDelegate

extension CameraManager: AVCapturePhotoCaptureDelegate {

    func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {
        guard
            error == nil,
            let data = photo.fileDataRepresentation(),
            let image = UIImage(data: data)
        else {
            print("Failed to capture photo")
            return
        }

        DispatchQueue.main.async {
            self.delegate?.didCapturePhoto(image)
        }
    }
}
