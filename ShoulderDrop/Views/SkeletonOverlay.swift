//
//  SkeletonOverlay.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 17/12/25.
//

import SwiftUI
import MLKitPoseDetection
import MLKitVision

struct SkeletonOverlay: View {

    let landmarks: [PoseLandmarkType: PoseLandmark]
    let imageSize: CGSize
    let viewSize: CGSize
    let result: ShoulderDropResult?

    var body: some View {
        Canvas { context, _ in

            let imageRect = aspectFitRect(
                imageSize: imageSize,
                viewSize: viewSize
            )

            func mapPoint(_ landmark: PoseLandmark) -> CGPoint {
                CGPoint(
                    x: imageRect.minX +
                        CGFloat(landmark.position.x / imageSize.width) * imageRect.width,
                    y: imageRect.minY +
                        CGFloat(landmark.position.y / imageSize.height) * imageRect.height
                )
            }

            // MARK: - Draw all joints
            for landmark in landmarks.values {
                let p = mapPoint(landmark)
                let joint = Path(
                    ellipseIn: CGRect(x: p.x - 4, y: p.y - 4, width: 8, height: 8)
                )
                context.fill(joint, with: .color(.cyan))
            }

            // MARK: - Skeleton connections
            let connections: [(PoseLandmarkType, PoseLandmarkType)] = [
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

            for (a, b) in connections {
                if let l1 = landmarks[a], let l2 = landmarks[b] {
                    var path = Path()
                    path.move(to: mapPoint(l1))
                    path.addLine(to: mapPoint(l2))
                    context.stroke(path, with: .color(.white), lineWidth: 2)
                }
            }

            // MARK: - Shoulder Drop Highlight
            if let left = landmarks[.leftShoulder],
               let right = landmarks[.rightShoulder] {

                let color: Color = {
                    switch result?.severity {
                    case .normal: return .green
                    case .mild:   return .yellow
                    case .severe: return .red
                    default:      return .gray
                    }
                }()

                var shoulderLine = Path()
                shoulderLine.move(to: mapPoint(left))
                shoulderLine.addLine(to: mapPoint(right))
                context.stroke(shoulderLine, with: .color(color), lineWidth: 5)
            }
        }
    }

    // MARK: - Aspect Fit
    private func aspectFitRect(
        imageSize: CGSize,
        viewSize: CGSize
    ) -> CGRect {

        let imageAspect = imageSize.width / imageSize.height
        let viewAspect = viewSize.width / viewSize.height

        if imageAspect > viewAspect {
            let scale = viewSize.width / imageSize.width
            let height = imageSize.height * scale
            return CGRect(
                x: 0,
                y: (viewSize.height - height) / 2,
                width: viewSize.width,
                height: height
            )
        } else {
            let scale = viewSize.height / imageSize.height
            let width = imageSize.width * scale
            return CGRect(
                x: (viewSize.width - width) / 2,
                y: 0,
                width: width,
                height: viewSize.height
            )
        }
    }
}
