//
//  LateralKneeAngleAnalyzer.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 22/12/25.
//

import CoreGraphics

enum LateralKneeFlexionAnalyzer {

    static func analyze(joints: [JointPoint.JointType: CGPoint]) -> Double? {

        guard
            let hip = joints[.leftHip] ?? joints[.rightHip],
            let knee = joints[.leftKnee] ?? joints[.rightKnee],
            let ankle = joints[.leftAnkle] ?? joints[.rightAnkle]
        else { return nil }

        let v1 = CGPoint(x: hip.x - knee.x, y: hip.y - knee.y)
        let v2 = CGPoint(x: ankle.x - knee.x, y: ankle.y - knee.y)

        let dot = Double(v1.x * v2.x + v1.y * v2.y)

        let mag1 = sqrt(Double(v1.x * v1.x + v1.y * v1.y))
        let mag2 = sqrt(Double(v2.x * v2.x + v2.y * v2.y))

        guard mag1 > 0, mag2 > 0 else { return nil }

        var angle = acos(dot / (mag1 * mag2)) * 180 / .pi

        // Straight leg is 180 degree, we want 0 degree
        return abs(180 - angle)
    }
}
