//
//  BodyPartsMapper.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 17/12/25.
//

import MLKitPoseDetection

enum BodyPartMapper {

    static func map(
        from landmarks: [PoseLandmarkType: PoseLandmark]
    ) -> [String] {

        var parts: [String] = []

        if landmarks.keys.contains(.leftShoulder) ||
           landmarks.keys.contains(.rightShoulder) {
            parts.append("SHOULDERS")
        }

        return parts
    }
}
