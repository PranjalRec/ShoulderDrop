//
//  HeadTiltAnalyzer.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 17/12/25.
//

import MLKitPoseDetection
import MLKitVision

enum HeadTiltAnalyzer {

    static func analyze(
        landmarks: [PoseLandmarkType: PoseLandmark]
    ) -> Double? {

        guard
            let left = landmarks[.leftEar],
            let right = landmarks[.rightEar]
        else { return nil }

        let dx = Double(right.position.x - left.position.x)
        let dy = Double(right.position.y - left.position.y)

        let angle = abs(atan2(dy, dx) * 180 / .pi)
        return angle
    }
}
