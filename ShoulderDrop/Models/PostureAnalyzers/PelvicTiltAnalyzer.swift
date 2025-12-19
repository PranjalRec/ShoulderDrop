//
//  PelvicTiltAnalyzer.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 17/12/25.
//

import CoreGraphics

enum PelvicTiltAnalyzer {

    static func analyze(
        points: [JointPoint.JointType: CGPoint]
    ) -> Double? {

        guard
            let left = points[.leftHip],
            let right = points[.rightHip]
        else { return nil }

        let dx = Double(right.x - left.x)
        let dy = Double(right.y - left.y)

        // Raw slope angle in degrees
        var rawAngle = atan2(dy, dx) * 180 / .pi

        // Make positive
        rawAngle = abs(rawAngle)

        // Normalize to 0 – 90 degrees range
        let angle = rawAngle > 90 ? 180 - rawAngle : rawAngle

        return angle
    }
}

extension PelvicTiltAnalyzer {

    static func analyzePosterior(
        points: [JointPoint.JointType: CGPoint]
    ) -> Double? {

        guard
            let left = points[.leftHip],
            let right = points[.rightHip]
        else { return nil }

        let dx = Double(right.x - left.x)
        let dy = Double(right.y - left.y)

        var rawAngle = atan2(dy, dx) * 180 / .pi
        rawAngle = abs(rawAngle)

        return rawAngle > 90 ? 180 - rawAngle : rawAngle
    }
}

