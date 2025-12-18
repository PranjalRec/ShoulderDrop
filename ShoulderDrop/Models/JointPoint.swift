//
//  JointPoint.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 18/12/25.
//

import SwiftUI

struct JointPoint: Identifiable {

    enum JointType: CaseIterable {
        case nose
        case leftEar
        case rightEar

        case leftShoulder
        case rightShoulder

        case leftElbow
        case rightElbow

        case leftWrist
        case rightWrist

        case leftHip
        case rightHip

        case leftKnee
        case rightKnee

        case leftAnkle
        case rightAnkle
    }

    let id = UUID()
    let type: JointType

    // Normalized point (0...1) relative to image size
    var point: CGPoint
}

