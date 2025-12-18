//
//  CameraViewModel.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 17/12/25.
//

//
//  CameraViewModel.swift
//  ShoulderDrop
//

import Foundation
import AVFoundation
import UIKit
import MLKitPoseDetection
import MLKitVision
import Combine

@MainActor
final class CameraViewModel: ObservableObject {

    // MARK: - Services
    private let cameraManager = CameraManager()
    private let poseDetector = PoseDetectionModel()

    private var cancellables = Set<AnyCancellable>()

    // MARK: - Image
    @Published var capturedImage: UIImage?

    // MARK: - Editable Skeleton (SOURCE OF TRUTH)
    @Published var joints: [JointPoint] = []

    // MARK: - Analysis Results
    @Published var shoulderDropResult: ShoulderDropResult?
    @Published var headTiltAngle: Double?
    @Published var headRotation: HeadRotationDirection?
    @Published var trunkLeanAngle: Double?
    @Published var pelvicTiltAngle: Double?
    @Published var kneeAlignment: KneeAlignment?

    // MARK: - Init
    init() {
        cameraManager.delegate = self
        cameraManager.configure()

        // CRITICAL: Observe joint mutations
        $joints
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.recalculatePosture()
            }
            .store(in: &cancellables)
    }

    // MARK: - Camera Controls
    func startSession() { cameraManager.start() }
    func stopSession() { cameraManager.stop() }
    func getSession() -> AVCaptureSession { cameraManager.getSession() }
    func takePhoto() { cameraManager.takePhoto() }

    // MARK: - Reset
    func resetCapture() {
        capturedImage = nil
        joints = []
        shoulderDropResult = nil
        headTiltAngle = nil
        headRotation = nil
        trunkLeanAngle = nil
        pelvicTiltAngle = nil
        kneeAlignment = nil
    }

    // MARK: - MLKit = App Joint Mapping
    private func mapMLKitType(
        _ type: PoseLandmarkType
    ) -> JointPoint.JointType? {

        switch type {
        case .nose: return .nose
        case .leftEar: return .leftEar
        case .rightEar: return .rightEar
        case .leftShoulder: return .leftShoulder
        case .rightShoulder: return .rightShoulder
        case .leftElbow: return .leftElbow
        case .rightElbow: return .rightElbow
        case .leftWrist: return .leftWrist
        case .rightWrist: return .rightWrist
        case .leftHip: return .leftHip
        case .rightHip: return .rightHip
        case .leftKnee: return .leftKnee
        case .rightKnee: return .rightKnee
        case .leftAnkle: return .leftAnkle
        case .rightAnkle: return .rightAnkle
        default: return nil
        }
    }

    // MARK: - Recalculate posture
    private func recalculatePosture() {

        guard !joints.isEmpty else { return }

        let map = Dictionary(
            uniqueKeysWithValues: joints.map { ($0.type, $0.point) }
        )

        shoulderDropResult =
            ShoulderDropAnalyzer.analyze(points: map)

        headTiltAngle =
            HeadTiltAnalyzer.analyze(points: map)

        headRotation =
            HeadRotationAnalyzer.analyze(points: map)

        trunkLeanAngle =
            TrunkLeanAnalyzer.analyze(points: map)

        pelvicTiltAngle =
            PelvicTiltAnalyzer.analyze(points: map)

        if let hip = map[.leftHip],
           let knee = map[.leftKnee],
           let ankle = map[.leftAnkle] {

            kneeAlignment =
                KneeAlignmentAnalyzer.analyze(
                    hip: hip,
                    knee: knee,
                    ankle: ankle
                )
        }
    }
}

// MARK: - Camera Delegate
extension CameraViewModel: CameraManagerDelegate {

    func didCapturePhoto(_ image: UIImage) {

        let normalizedImage = image.normalizedUpOrientation()
        capturedImage = normalizedImage

        poseDetector.detectPose(from: normalizedImage) { landmarks in

            self.joints = landmarks.compactMap { key, value in
                guard let jointType = self.mapMLKitType(key) else {
                    return nil
                }

                return JointPoint(
                    type: jointType,
                    point: CGPoint(
                        x: value.position.x / normalizedImage.size.width,
                        y: value.position.y / normalizedImage.size.height
                    )
                )
            }
        }
    }
}
