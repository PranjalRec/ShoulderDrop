//
//  LateralForwardHeadAnalyzer.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 22/12/25.
//
//

import CoreGraphics

// Clinical Forward Head Posture (FHP)
// Displays deviation from perfect vertical.
// Perfect neck = 0 degree
// More forward = larger angle
enum LateralForwardHeadAnalyzer {

    static func analyze(points: [JointPoint.JointType: CGPoint]) -> Double? {

        guard
            let ear = points[.leftEar] ?? points[.rightEar],
            let shoulder = points[.leftShoulder] ?? points[.rightShoulder]
        else { return nil }

        // Vector ear → shoulder
        let dx = Double(ear.x - shoulder.x)
        let dy = Double(ear.y - shoulder.y)

        // Absolute raw angle against horizontal
        var raw = abs(atan2(dy, dx) * 180 / .pi)

        // Normalize to 0–90
        if raw > 90 { raw = 180 - raw }

        // CLINICAL DEVIATION FORMULA:
        // 90 degree is perfect vertical
        let deviation = abs(90 - raw)

        return deviation
    }
}
