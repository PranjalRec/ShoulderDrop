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

    // MARK: - VIEW ORIENTATION
    enum ViewOrientation: String {
        case anterior      // front
        case posterior     // back
        case lateral       // side
    }

    // MARK: - PUBLISHED UI STATE
    @Published var orientation: ViewOrientation = .anterior
    @Published var capturedImage: UIImage?
    @Published var joints: [JointPoint] = []

    // MARK: - REGULAR (FRONT/BACK) METRICS
    @Published var shoulderDropResult: ShoulderDropResult?
    @Published var headTiltAngle: Double?
    @Published var headRotation: HeadRotationDirection?
    @Published var trunkLeanAngle: Double?
    @Published var pelvicTiltAngle: Double?
    @Published var kneeAlignment: KneeAlignment?

    // MARK: - LATERAL METRICS
    @Published var lateralResults: [LateralMetric: Double] = [:]

    // MARK: - SERVICES
    private let cameraManager = CameraManager()
    private let poseDetector = PoseDetectionModel()
    private var cancellables = Set<AnyCancellable>()

    // MARK: - INIT
    init() {
        cameraManager.delegate = self
        cameraManager.configure()

        // Auto recalc posture when joints move manually
        $joints
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.recalculatePosture()
            }
            .store(in: &cancellables)
    }

    // MARK: - CAMERA CONTROLS
    func startSession() { cameraManager.start() }
    func stopSession() { cameraManager.stop() }
    func getSession() -> AVCaptureSession { cameraManager.getSession() }
    func takePhoto() { cameraManager.takePhoto() }

    // MARK: - RESET
    func resetCapture() {
        capturedImage = nil
        joints = []

        // front/back
        shoulderDropResult = nil
        headTiltAngle = nil
        headRotation = nil
        trunkLeanAngle = nil
        pelvicTiltAngle = nil
        kneeAlignment = nil

        // lateral
        lateralResults = [:]
    }

    // MARK: - SWITCH ORIENTATION (NO DATA RESET)
    func switchOrientation(to new: ViewOrientation) {
        orientation = new
        recalculatePosture()
    }

    // MARK: - MLKIT → JointType MAPPER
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

    // MARK: - RECALCULATE POSTURE (CORE)
    private func recalculatePosture() {

        guard !joints.isEmpty else { return }

        let map = Dictionary(uniqueKeysWithValues: joints.map { ($0.type, $0.point) })
        // FRONT / BACK MODE
        if orientation == .anterior || orientation == .posterior {

            // Shoulder drop
            shoulderDropResult = ShoulderDropAnalyzer.analyze(points: map)
            
            // Trunk lean
            trunkLeanAngle = TrunkLeanAnalyzer.analyze(points: map)
            
            // Pelvic tilt
            pelvicTiltAngle = PelvicTiltAnalyzer.analyze(points: map)

            // Knee (front view uses L/R same)
            if let hip = map[.leftHip],
               let knee = map[.leftKnee],
               let ankle = map[.leftAnkle] {
                kneeAlignment = KneeAlignmentAnalyzer.analyze(
                    hip: hip, knee: knee, ankle: ankle
                )
            }

            // Only anterior shows head tilt/rotation
            if orientation == .anterior {
                headTiltAngle = HeadTiltAnalyzer.analyze(points: map)
                headRotation = HeadRotationAnalyzer.analyze(points: map)
            } else {
                headTiltAngle = nil
                headRotation = nil
            }

            // Lateral metrics cleared
            lateralResults = [:]
            return
        }
        // LATERAL MODE

        if orientation == .lateral {

            // hide front/back metrics
            shoulderDropResult = nil
            headTiltAngle = nil
            headRotation = nil
            kneeAlignment = nil
            trunkLeanAngle = nil
            pelvicTiltAngle = nil

            // compute lateral using matrix
            lateralResults = LateralMatrix.analyze(joints: map)
        }
    }
}

// MARK: - CAMERA DELEGATE
// MARK: - CameraManagerDelegate
extension CameraViewModel: CameraManagerDelegate {

    func didCapturePhoto(_ image: UIImage) {

        let normalized = image.normalizedUpOrientation()
        self.capturedImage = normalized

        poseDetector.detectPose(from: normalized) { landmarks in

            // Convert MLKit → JointPoint array
            self.joints = landmarks.compactMap { key, value in
                guard let jointType = self.mapMLKitType(key) else { return nil }

                return JointPoint(
                    type: jointType,
                    point: CGPoint(
                        x: value.position.x / normalized.size.width,
                        y: value.position.y / normalized.size.height
                    )
                )
            }
            // MARK: - AUTO ORIENTATION DETECTION
            let map = Dictionary(uniqueKeysWithValues: self.joints.map { ($0.type, $0.point) })

            let detectedOrientation = AutoOrientation.detect(points: map)
            self.orientation = detectedOrientation

            // MARK: - TRIGGER ANALYSIS
            self.recalculatePosture()
        }
    }
}
