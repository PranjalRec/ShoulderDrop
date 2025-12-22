//
//  AutoOrientation.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 22/12/25.
//

import CoreGraphics

enum AutoOrientation {

    static func detect(points: [JointPoint.JointType: CGPoint]) -> CameraViewModel.ViewOrientation {

        guard let leftEar = points[.leftEar],
              let rightEar = points[.rightEar] else {

            // One ear missing → LATERAL 100% guaranteed
            return .lateral
        }

        // Nose may be missing in posterior / sometimes in lateral
        let nose = points[.nose]

        let earDistance = abs(leftEar.x - rightEar.x)    // width metric
        let earHeightDiff = abs(leftEar.y - rightEar.y)  // tilt metric

        // Nose offset (if nose exists, else max value)
        var noseOffset: CGFloat = 2.0
        if let nose = nose {
            let midX = (leftEar.x + rightEar.x) / 2
            noseOffset = abs(nose.x - midX)
        }
        
        // MARK: POSTERIOR (Back View)
        // Logic:
        // 1. Nose missing OR extremely centered
        // 2. Ear distance LARGE (MLKit fabricates back ears WIDER)
        // 3. Ear height ~ same level

        if nose == nil || noseOffset < 0.015 {
            if earDistance > 0.28 && earHeightDiff < 0.03 {
                return .posterior
            }
        }
        // MARK: LATERAL (Side View)

        // Logic:
        // 1. Ear distance VERY SMALL (MLKit squeezes ears together)
        // 2. Nose offset LARGE

        if earDistance < 0.14 && noseOffset > 0.05 {
            return .lateral
        }
        
        // MARK: ANTERIOR (Front View)
        // Logic:
        // 1. Ear distance medium (0.18 - 0.26)
        // 2. Nose centered

        if (0.17 ... 0.27).contains(earDistance) &&
            noseOffset < 0.04 {
            return .anterior
        }

        // FALLBACK: Front View
        return .anterior
    }
}
