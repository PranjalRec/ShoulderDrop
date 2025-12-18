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
    let angle: Double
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

        let rawAngle = atan2(dy, dx) * 180 / .pi
        let angle = abs(90 - abs(rawAngle))   

        let severity: ShoulderDropSeverity
        switch angle {
        case 0...2: severity = .normal
        case 2...6: severity = .mild
        default: severity = .severe
        }

        return ShoulderDropResult(angle: angle, severity: severity)
    }

}
