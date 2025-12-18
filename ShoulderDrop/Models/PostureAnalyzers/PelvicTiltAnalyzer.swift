//
//  PelvicTiltAnalyzer.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 17/12/25.
//

//
//  PelvicTiltAnalyzer.swift
//  ShoulderDrop
//

import CoreGraphics

enum PelvicTiltAnalyzer {

    // Returns pelvic tilt angle in degrees (0 degree = level pelvis)
    static func analyze(
        points: [JointPoint.JointType: CGPoint]
    ) -> Double? {

        guard
            let left = points[.leftHip],
            let right = points[.rightHip]
        else { return nil }

        let dx = Double(right.x - left.x)
        let dy = Double(right.y - left.y)

        let rawAngle = atan2(dy, dx) * 180 / .pi
        let angle = abs(90 - abs(rawAngle))

        return angle
    }
}
