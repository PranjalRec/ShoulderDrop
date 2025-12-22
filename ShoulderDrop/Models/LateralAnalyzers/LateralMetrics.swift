//
//  LateralMetrics.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 22/12/25.
//


import CoreGraphics

// MARK: - Lateral Metric Keys (UI-facing names)
enum LateralMetric: String, CaseIterable {

    case headTilt          = "Head Tilt"
    case forwardHead       = "Forward Head Angle"
    case trunkAngle        = "Trunk Angle"
    case pelvicTilt        = "Pelvic Tilt"
    case kneeAngle         = "Knee Angle"
}



// MARK: - LateralMatrix
// PURPOSE:
// This file routes lateral joint data → correct analyzer → returns a typed result
// ContentView will read this matrix and decide what to show on screen
// depending on whether user selects LATERAL VIEW.
//
// IMPORTANT: All analyzers used here must exist in LateralAnalyzers folder.
//
struct LateralMatrix {

    // MARK: - Main Lateral Analysis Function
    // INPUT:
    //   - joints: normalized joint dictionary from CameraViewModel
    //
    // OUTPUT:
    //   Dictionary<LateralMetric, Double> so UI can directly show formatted values.
    //
    static func analyze(
        joints: [JointPoint.JointType: CGPoint]
    ) -> [LateralMetric: Double] {

        var results: [LateralMetric: Double] = [:]

        // LATERAL HEAD TILT
        if let angle = LateralHeadTiltAnalyzer.analyze(joints: joints) {
            results[.headTilt] = angle
        }

        // FORWARD HEAD POSTURE (FHP)
        if let fhp = LateralForwardHeadAnalyzer.analyze(points: joints) {
            results[.forwardHead] = fhp
        }

        // TRUNK ANGLE (side lean)
        if let trunk = LateralTrunkAngleAnalyzer.analyze(joints: joints) {
            results[.trunkAngle] = trunk
        }

        // PELVIC TILT (lateral view)
        if let pelvic = LateralPelvicTiltAnalyzer.analyze(joints: joints) {
            results[.pelvicTilt] = pelvic
        }
        // KNEE ANGLE (side flexion)
        if let knee = LateralKneeFlexionAnalyzer.analyze(joints: joints) {
            results[.kneeAngle] = knee
        }

        return results
    }
}
