//
//  KneeAlignmentAnalyzer.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 17/12/25.
//

import CoreGraphics

enum KneeAlignmentAnalyzer {

    static func analyze(
        hip: CGPoint,
        knee: CGPoint,
        ankle: CGPoint
    ) -> KneeAlignment {

        let dx1 = knee.x - hip.x
        let dx2 = ankle.x - knee.x

        if dx1 * dx2 < 0 {
            return .valgus
        } else if abs(dx2) > abs(dx1) {
            return .varus
        }

        return .normal
    }
}
