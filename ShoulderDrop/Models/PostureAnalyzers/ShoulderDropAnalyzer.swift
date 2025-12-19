    //
    //  ShoulderDropAnalyzer.swift
    //  ShoulderDrop
    //
    //  Created by Akash Yadav on 17/12/25.
    //

import CoreGraphics

enum ShoulderDropSeverity: String {
    case normal = "Normal"
    case mild = "Mild"
    case severe = "Severe"
}

struct ShoulderDropResult {
    let angle: Double       // 0 – 90 degrees
    let severity: ShoulderDropSeverity
}

enum ShoulderDropAnalyzer {

    static func analyze(
        points: [JointPoint.JointType: CGPoint]
    ) -> ShoulderDropResult? {

        guard
            let left = points[.leftShoulder],
            let right = points[.rightShoulder]
        else { return nil }

        let dx = Double(right.x - left.x)
        let dy = Double(right.y - left.y)

        // Angle of the shoulder line
        var rawAngle = atan2(dy, dx) * 180 / .pi

        // Convert negative angle to positive
        rawAngle = abs(rawAngle)

        // Normalize: keep angle between 0 and 90 degrees
        let angle = rawAngle > 90 ? 180 - rawAngle : rawAngle

        // Severity thresholds
        let severity: ShoulderDropSeverity
        switch angle {
        case 0...2: severity = .normal
        case 2...6: severity = .mild
        default: severity = .severe
        }

        return ShoulderDropResult(angle: angle, severity: severity)
    }
}

extension ShoulderDropAnalyzer {

    static func analyzePosterior(
        points: [JointPoint.JointType: CGPoint]
    ) -> ShoulderDropResult? {

        guard
            let left = points[.leftShoulder],
            let right = points[.rightShoulder]
        else { return nil }

        let dx = Double(right.x - left.x)
        let dy = Double(right.y - left.y)

        var rawAngle = atan2(dy, dx) * 180 / .pi
        rawAngle = abs(rawAngle)

        let angle = rawAngle > 90 ? 180 - rawAngle : rawAngle

        // Severity identical to anterior for now
        let severity: ShoulderDropSeverity =
            angle < 2 ? .normal :
            angle < 6 ? .mild :
            .severe

        return ShoulderDropResult(angle: angle, severity: severity)
    }
}
