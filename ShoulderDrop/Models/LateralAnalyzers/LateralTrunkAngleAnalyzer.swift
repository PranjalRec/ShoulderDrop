//
//  LateralTrunkAngleAnalyzer.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 22/12/25.
//


import CoreGraphics

// In lateral view, trunk angle is the tilt of shoulder–hip line versus vertical axis.
enum LateralTrunkAngleAnalyzer {

    static func analyze(joints: [JointPoint.JointType: CGPoint]) -> Double? {

        guard
            let shoulder = joints[.leftShoulder] ?? joints[.rightShoulder],
            let hip = joints[.leftHip] ?? joints[.rightHip]
        else { return nil }

        let dx = Double(shoulder.x - hip.x)
        let dy = Double(hip.y - shoulder.y)

        let raw = atan2(dx, dy) * 180 / .pi

        return abs(raw)
    }
}
