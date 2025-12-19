//
//  KneeAlignmentAnalyzer.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 17/12/25.
//

import CoreGraphics

enum KneeAlignment: String {
    case normal = "Normal"
    case varus = "Varus"
    case valgus = "Valgus"
}

enum KneeAlignmentAnalyzer {

    static func analyze(
        hip: CGPoint,
        knee: CGPoint,
        ankle: CGPoint
    ) -> KneeAlignment {

        // Vectors
        let v1 = CGPoint(x: hip.x - knee.x, y: hip.y - knee.y)
        let v2 = CGPoint(x: ankle.x - knee.x, y: ankle.y - knee.y)

        // Dot product
        let dot = Double(v1.x * v2.x + v1.y * v2.y)

        // Magnitudes
        let mag1 = sqrt(Double(v1.x * v1.x + v1.y * v1.y))
        let mag2 = sqrt(Double(v2.x * v2.x + v2.y * v2.y))

        guard mag1 > 0, mag2 > 0 else { return .normal }

        // Angle at knee joint (degrees)
        let cosAngle = dot / (mag1 * mag2)
        let angle = acos(max(min(cosAngle, 1.0), -1.0)) * 180 / .pi

        // CLASSIFICATION
        if angle < 170 {
            return .valgus        // Knees inward
        } else if angle > 190 {
            return .varus         // Knees outward
        } else {
            return .normal        // Neutral
        }
    }
}

extension KneeAlignmentAnalyzer {
    static func analyzePosterior(
        hip: CGPoint,
        knee: CGPoint,
        ankle: CGPoint
    ) -> KneeAlignment {
        analyze(hip: hip, knee: knee, ankle: ankle)
    }
}
