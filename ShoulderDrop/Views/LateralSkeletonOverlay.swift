//
//  LateralSkeletonOverlay.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 22/12/25.
//

import SwiftUI

struct LateralSkeletonOverlay: View {

    @Binding var joints: [JointPoint]

    let imageSize: CGSize
    let viewSize: CGSize

    var body: some View {

        let rect = aspectFitRect(imageSize: imageSize, viewSize: viewSize)

        ZStack {

            // MARK: - Draw Lateral Skeleton
            Canvas { ctx, _ in

                func map(_ jp: JointPoint) -> CGPoint {
                    CGPoint(
                        x: rect.minX + jp.point.x * rect.width,
                        y: rect.minY + jp.point.y * rect.height
                    )
                }

                // Visible joints from lateral side
                let lateralConnections: [(JointPoint.JointType, JointPoint.JointType)] = [

                    // Head
                    (.leftEar, .leftShoulder),
                    (.rightEar, .rightShoulder),

                    // Spine line
                    (.leftShoulder, .leftHip),
                    (.rightShoulder, .rightHip),

                    (.leftHip, .leftKnee),
                    (.leftKnee, .leftAnkle),

                    (.rightHip, .rightKnee),
                    (.rightKnee, .rightAnkle)
                ]

                for (a, b) in lateralConnections {
                    if let p1 = joints.first(where: { $0.type == a }),
                       let p2 = joints.first(where: { $0.type == b }) {

                        var path = Path()
                        path.move(to: map(p1))
                        path.addLine(to: map(p2))
                        ctx.stroke(path, with: .color(.white), lineWidth: 2)
                    }
                }
            }

            // MARK: - Draggable Joints
            ForEach($joints) { $joint in

                // Only show joints that are valid for lateral view
                if LateralValidJoints.contains(joint.type) {

                    JointHandle(
                        joint: $joint,
                        imageSize: imageSize,
                        viewSize: viewSize
                    )
                }
            }
        }
    }

    // MARK: - AspectFit
    private func aspectFitRect(imageSize: CGSize, viewSize: CGSize) -> CGRect {

        let imageAspect = imageSize.width / imageSize.height
        let viewAspect = viewSize.width / viewSize.height

        if imageAspect > viewAspect {
            let scale = viewSize.width / imageSize.width
            let h = imageSize.height * scale
            return CGRect(
                x: 0,
                y: (viewSize.height - h) / 2,
                width: viewSize.width,
                height: h
            )
        } else {
            let scale = viewSize.height / imageSize.height
            let w = imageSize.width * scale
            return CGRect(
                x: (viewSize.width - w) / 2,
                y: 0,
                width: w,
                height: viewSize.height
            )
        }
    }
}

// MARK: - Valid joints visible in lateral view
let LateralValidJoints: [JointPoint.JointType] = [
    .leftEar, .rightEar,
    .leftShoulder, .rightShoulder,
    .leftHip, .rightHip,
    .leftKnee, .rightKnee,
    .leftAnkle, .rightAnkle
]
