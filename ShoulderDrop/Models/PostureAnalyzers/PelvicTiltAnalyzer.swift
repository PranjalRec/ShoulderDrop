//
//  PelvicTiltAnalyzer.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 17/12/25.
//

import MLKitPoseDetection
import MLKitVision

enum PelvicTiltAnalyzer {

    static func analyze(
        landmarks: [PoseLandmarkType: PoseLandmark]
    ) -> Double? {

        guard
            let left = landmarks[.leftHip],
            let right = landmarks[.rightHip]
        else { return nil }

        let dx = Double(right.position.x - left.position.x)
        let dy = Double(right.position.y - left.position.y)

        return abs(atan2(dy, dx) * 180 / .pi)
    }
}
