//
//  LateralHeadTiltAnalyzer.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 22/12/25.
//

import CoreGraphics

enum LateralHeadTiltAnalyzer {

    static func analyze(joints: [JointPoint.JointType: CGPoint]) -> Double? {

        guard
            let ear = joints[.leftEar] ?? joints[.rightEar],
            let shoulder = joints[.leftShoulder] ?? joints[.rightShoulder]
        else { return nil }

        let dx = Double(ear.x - shoulder.x)
        let dy = Double(ear.y - shoulder.y)

        let raw = atan2(dy, dx) * 180 / .pi

        // Convert horizontal reference → vertical reference
        let verticalAngle = abs(90 - abs(raw))

        return verticalAngle
    }
}
