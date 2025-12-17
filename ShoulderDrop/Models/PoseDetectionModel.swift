//
//  PoseDetectionModel.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 17/12/25.
//

import UIKit
import MLKitPoseDetection
import MLKitVision

final class PoseDetectionModel {

    private let detector: PoseDetector

    init() {
        let options = PoseDetectorOptions()
        options.detectorMode = .singleImage
        self.detector = PoseDetector.poseDetector(options: options)
    }

    func detectPose(
        from image: UIImage,
        completion: @escaping ([PoseLandmarkType: PoseLandmark]) -> Void
    ) {
        let visionImage = VisionImage(image: image)
        visionImage.orientation = image.imageOrientation

        detector.process(visionImage) { poses, error in
            guard error == nil, let pose = poses?.first else {
                completion([:])
                return
            }

            var result: [PoseLandmarkType: PoseLandmark] = [:]

            for landmark in pose.landmarks {
                result[landmark.type] = landmark
            }

            completion(result)
        }
    }
}
