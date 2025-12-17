//
//  ShoulderDropAnalyzer.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 17/12/25.
//

import MLKitPoseDetection
import CoreGraphics
import MLKitVision


enum ShoulderDropSeverity: String {
    case normal = "Normal"
    case mild = "Mild"
    case severe = "Severe"
}

struct ShoulderDropResult {
    let angle: Double        // deviation from horizontal
    let severity: ShoulderDropSeverity
}

enum ShoulderDropAnalyzer {

    static func analyze(
        landmarks: [PoseLandmarkType: PoseLandmark]
    ) -> ShoulderDropResult? {

        guard
            let left = landmarks[.leftShoulder],
            let right = landmarks[.rightShoulder]
        else { return nil }

        // x and y between shoulders
        let dx = Double(right.position.x - left.position.x)
        let dy = Double(right.position.y - left.position.y)

        // Raw angle of shoulder line
        let rawAngle = atan2(dy, dx) * 180 / .pi

        // Normalize  deviation from horizontal (0 degree is perfect)
        let deviation = abs(rawAngle)

        // Severity classification (clinically reasonable thresholds)
        let severity: ShoulderDropSeverity
        switch deviation {
        case 0...2:
            severity = .normal
        case 2...6:
            severity = .mild
        default:
            severity = .severe
        }

        return ShoulderDropResult(
            angle: deviation,
            severity: severity
        )
    }
}
