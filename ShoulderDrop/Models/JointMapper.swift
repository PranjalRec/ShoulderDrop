//
//  JointMapper.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 18/12/25.
//

import MLKitPoseDetection
import MLKitVision

import MLKitPoseDetection

enum JointMapper {

    static let connections: [(PoseLandmarkType, PoseLandmarkType)] = [
        (.leftShoulder, .rightShoulder),
        (.leftShoulder, .leftElbow),
        (.leftElbow, .leftWrist),
        (.rightShoulder, .rightElbow),
        (.rightElbow, .rightWrist),

        (.leftShoulder, .leftHip),
        (.rightShoulder, .rightHip),
        (.leftHip, .rightHip),

        (.leftHip, .leftKnee),
        (.leftKnee, .leftAnkle),
        (.rightHip, .rightKnee),
        (.rightKnee, .rightAnkle),

        (.leftEar, .rightEar),
        (.nose, .leftEar),
        (.nose, .rightEar)
    ]
}
