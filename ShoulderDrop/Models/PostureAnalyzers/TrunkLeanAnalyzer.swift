//
//  TrunkLeanAnalyzer.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 17/12/25.
//


import CoreGraphics

enum TrunkLeanAnalyzer {

    // Returns trunk lean angle in degrees (0 Degree = upright)
    static func analyze(
        points: [JointPoint.JointType: CGPoint]
    ) -> Double? {

        guard
            let ls = points[.leftShoulder],
            let rs = points[.rightShoulder],
            let lh = points[.leftHip],
            let rh = points[.rightHip]
        else { return nil }

        let shoulderMid = CGPoint(
            x: (ls.x + rs.x) / 2,
            y: (ls.y + rs.y) / 2
        )

        let hipMid = CGPoint(
            x: (lh.x + rh.x) / 2,
            y: (lh.y + rh.y) / 2
        )

        let dx = Double(shoulderMid.x - hipMid.x)
        let dy = Double(hipMid.y - shoulderMid.y)

        let rawAngle = atan2(dx, dy) * 180 / .pi
        let angle = abs(rawAngle)             //  vertical-referenced

        return angle
    }
}

extension TrunkLeanAnalyzer {
    static func analyzePosterior(
        points: [JointPoint.JointType: CGPoint]
    ) -> Double? {

        return analyze(points: points)   // Same logic
    }
}
