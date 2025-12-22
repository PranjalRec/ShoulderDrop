//
//  LateralPelvicTiltAnalyzer.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 22/12/25.
//

import CoreGraphics

enum LateralPelvicTiltAnalyzer {

    static func analyze(joints: [JointPoint.JointType: CGPoint]) -> Double? {

        guard
            let hip = joints[.leftHip] ?? joints[.rightHip],
            let knee = joints[.leftKnee] ?? joints[.rightKnee]
        else { return nil }

        let dx = Double(knee.x - hip.x)
        let dy = Double(knee.y - hip.y)

        let raw = atan2(dy, dx) * 180 / .pi

        // Normalize relative to vertical reference
        return abs(90 - abs(raw))
    }
}
