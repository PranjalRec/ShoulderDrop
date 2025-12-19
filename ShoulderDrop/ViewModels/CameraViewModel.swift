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
import MLKitVision

@MainActor
final class CameraViewModel: ObservableObject {

    // MARK: - View Orientation (Front / Back)
    enum ViewOrientation: String {
        case anterior   // Front view
        case posterior  // Back view
    }

    // MARK: - Published State (UI Reactive)
    @Published var orientation: ViewOrientation = .anterior       // Current selected view
    @Published var capturedImage: UIImage?                        // Photo to analyze
    @Published var joints: [JointPoint] = []                      // Editable joints

    // MARK: - Published Analysis Results
    @Published var shoulderDropResult: ShoulderDropResult?
    @Published var headTiltAngle: Double?
    @Published var headRotation: HeadRotationDirection?
    @Published var trunkLeanAngle: Double?
    @Published var pelvicTiltAngle: Double?
    @Published var kneeAlignment: KneeAlignment?

    // MARK: - Private Services
    private let cameraManager = CameraManager()
    private let poseDetector = PoseDetectionModel()
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Init
    init() {
        cameraManager.delegate = self
        cameraManager.configure()

        // MARK: (CRITICAL)
        // Recalculate results whenever user moves a joint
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

    // MARK: - Reset (When pressing BACK Arrow)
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

    // MARK: - View Orientation Switch
    // IMPORTANT: Do not reset analysis when switching.
    func switchOrientation(to new: ViewOrientation) {
        orientation = new
        // No resets here. Switching Front ↔ Back should NOT remove results.
    }

    // MARK: - MLKit Landmark → JointType Mapping
    private func mapMLKitType(_ type: PoseLandmarkType) -> JointPoint.JointType? {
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
        default:
            return nil
        }
    }

    // MARK: - Recalculate Posture (When joints update)
    private func recalculatePosture() {

        guard !joints.isEmpty else { return }

        // Map normalized joint positions
        let map = Dictionary(uniqueKeysWithValues: joints.map { ($0.type, $0.point) })

        // Always computed metrics (front + back)
        shoulderDropResult = ShoulderDropAnalyzer.analyze(points: map)
        trunkLeanAngle = TrunkLeanAnalyzer.analyze(points: map)
        pelvicTiltAngle = PelvicTiltAnalyzer.analyze(points: map)

        // Knee alignment (left side only)
        if let hip = map[.leftHip],
           let knee = map[.leftKnee],
           let ankle = map[.leftAnkle] {

            kneeAlignment = KneeAlignmentAnalyzer.analyze(
                hip: hip,
                knee: knee,
                ankle: ankle
            )
        }

        // MARK: - Show these ONLY in anterior view
        if orientation == .anterior {
            headTiltAngle = HeadTiltAnalyzer.analyze(points: map)
            headRotation = HeadRotationAnalyzer.analyze(points: map)
        } else {
            headTiltAngle = nil
            headRotation = nil
        }
    }
}


// MARK: - CameraManagerDelegate
extension CameraViewModel: CameraManagerDelegate {

    // MARK: - Handle Captured Photo
    func didCapturePhoto(_ image: UIImage) {

        let normalizedImage = image.normalizedUpOrientation()
        self.capturedImage = normalizedImage

        // Run MLKit pose detection
        poseDetector.detectPose(from: normalizedImage) { landmarks in

            self.joints = landmarks.compactMap { key, value in
                guard let jointType = self.mapMLKitType(key) else { return nil }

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
