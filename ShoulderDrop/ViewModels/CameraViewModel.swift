//
//  CameraViewModel.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 17/12/25.
//

import Foundation
import AVFoundation
import UIKit
import MLKitPoseDetection
import Combine

@MainActor
final class CameraViewModel: ObservableObject {

    private let cameraManager = CameraManager()
    private let poseDetector = PoseDetectionModel()

    @Published var shoulderDropResult: ShoulderDropResult?
    @Published var capturedImage: UIImage?
    @Published var detectedLandmarks: [PoseLandmarkType: PoseLandmark] = [:]

    @Published var headTiltAngle: Double?
    @Published var headRotation: HeadRotationDirection?
    @Published var trunkLeanAngle: Double?
    @Published var pelvicTiltAngle: Double?
    @Published var kneeAlignment: KneeAlignment?


    init() {
        cameraManager.delegate = self
        cameraManager.configure()
    }

    func startSession() {
        cameraManager.start()
    }

    func stopSession() {
        cameraManager.stop()
    }

    func getSession() -> AVCaptureSession {
        cameraManager.getSession()
    }

    func takePhoto() {
        cameraManager.takePhoto()
    }

    func resetCapture() {
        capturedImage = nil
        detectedLandmarks = [:]
        shoulderDropResult = nil
        headTiltAngle = nil
        headRotation = nil
        trunkLeanAngle = nil
        pelvicTiltAngle = nil
    }
}

// MARK: - CameraManagerDelegate
extension CameraViewModel: CameraManagerDelegate {

    func didCapturePhoto(_ image: UIImage) {

        let normalizedImage = image.normalizedUpOrientation()
        self.capturedImage = normalizedImage

        poseDetector.detectPose(from: normalizedImage) { landmarks in

            // SAFE: already on MainActor
            self.detectedLandmarks = landmarks

            self.shoulderDropResult =
                ShoulderDropAnalyzer.analyze(landmarks: landmarks)

            self.headTiltAngle =
                HeadTiltAnalyzer.analyze(landmarks: landmarks)

            self.headRotation =
                HeadRotationAnalyzer.analyze(landmarks: landmarks)

            self.trunkLeanAngle =
                TrunkLeanAnalyzer.analyze(landmarks: landmarks)

            self.pelvicTiltAngle =
                PelvicTiltAnalyzer.analyze(landmarks: landmarks)
            
            if let leftHip = landmarks[.leftHip],let leftKnee = landmarks[.leftKnee],let leftAnkle = landmarks[.leftAnkle] {
            self.kneeAlignment =
                KneeAlignmentAnalyzer.analyze(
                        hip: leftHip,
                        knee: leftKnee,
                        ankle: leftAnkle
                    )
            }

        }
    }
}
