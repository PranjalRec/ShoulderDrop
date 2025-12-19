//
//  HeadRotationAnalyzer.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 17/12/25.
//

import CoreGraphics

enum HeadRotationDirection: String {
    case left = "Left"
    case right = "Right"
    case neutral = "Neutral"
}

enum HeadRotationAnalyzer {

    static func analyze(
        points: [JointPoint.JointType: CGPoint]
    ) -> HeadRotationDirection? {

        guard
            let nose = points[.nose],
            let leftEar = points[.leftEar],
            let rightEar = points[.rightEar]
        else { return nil }

        let earMidX = (leftEar.x + rightEar.x) / 2
        let delta = nose.x - earMidX
        let threshold: CGFloat = 0.015

        if abs(delta) < threshold {
            return .neutral
        }

        return delta > 0 ? .left : .right
    }
}
