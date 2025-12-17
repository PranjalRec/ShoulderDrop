//
//  HeadRotationAnalyzer.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 17/12/25.
//

import MLKitPoseDetection
import MLKitVision
import CoreGraphics

enum HeadRotationAnalyzer {

    static func analyze(
        landmarks: [PoseLandmarkType: PoseLandmark]
    ) -> HeadRotationDirection? {

        guard
            let nose = landmarks[.nose],
            let leftEar = landmarks[.leftEar],
            let rightEar = landmarks[.rightEar]
        else { return nil }

        // Midpoint between ears
        let earMidX: CGFloat = (leftEar.position.x + rightEar.position.x) / 2.0

        // Horizontal offset of nose
        let delta: CGFloat = nose.position.x - earMidX

        // Threshold in normalized coordinates
        let threshold: CGFloat = 0.015

        if abs(delta) < threshold {
            return .neutral
        }

        // Front camera correction (mirrored image)
        return delta > 0 ? .left : .right
    }
}
