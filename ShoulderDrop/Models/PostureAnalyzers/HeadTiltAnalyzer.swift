//
//  HeadTiltAnalyzer.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 17/12/25.
//

import CoreGraphics

enum HeadTiltAnalyzer {

    static func analyze(
        points: [JointPoint.JointType: CGPoint]
    ) -> Double? {

        guard
            let left = points[.leftEar],
            let right = points[.rightEar]
        else { return nil }

        let dx = Double(right.x - left.x)
        let dy = Double(right.y - left.y)

        return abs(atan2(dy, dx) * 180 / .pi)
    }
}
