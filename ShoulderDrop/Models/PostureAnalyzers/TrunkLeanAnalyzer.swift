//
//  TrunkLeanAnalyzer.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 17/12/25.
//

import MLKitPoseDetection
import MLKitVision

enum TrunkLeanAnalyzer {

    static func analyze(
        landmarks: [PoseLandmarkType: PoseLandmark]
    ) -> Double? {

        guard
            let ls = landmarks[.leftShoulder],
            let rs = landmarks[.rightShoulder],
            let lh = landmarks[.leftHip],
            let rh = landmarks[.rightHip]
        else { return nil }

        let shoulderMidX = (ls.position.x + rs.position.x) / 2
        let hipMidX = (lh.position.x + rh.position.x) / 2

        let dx = Double(shoulderMidX - hipMidX)
        let dy = Double(rs.position.y - rh.position.y)

        let angle = abs(atan2(dx, dy) * 180 / .pi)
        return angle
    }
}
