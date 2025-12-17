//
//  KneeAlignmentAnalyzer.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 17/12/25.
//

import MLKitPoseDetection
import MLKitVision

enum KneeAlignment {
    case normal, varus, valgus
}

enum KneeAlignmentAnalyzer {

    static func analyze(
        hip: PoseLandmark,
        knee: PoseLandmark,
        ankle: PoseLandmark
    ) -> KneeAlignment {

        let dx1 = knee.position.x - hip.position.x
        let dx2 = ankle.position.x - knee.position.x

        if dx1 * dx2 < 0 {
            return .valgus
        } else if abs(dx2) > abs(dx1) {
            return .varus
        }
        return .normal
    }
}
