//
//  EditableSkeletonOverlay.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 18/12/25.
//

import SwiftUI

struct EditableSkeletonOverlay: View {

    @Binding var joints: [JointPoint]

    let imageSize: CGSize
    let viewSize: CGSize
    let shoulderResult: ShoulderDropResult?

    var body: some View {

        let rect = aspectFitRect(imageSize: imageSize, viewSize: viewSize)

        ZStack {

            // MARK: - Draw Skeleton
            Canvas { ctx, _ in

                func map(_ jp: JointPoint) -> CGPoint {
                    CGPoint(
                        x: rect.minX + jp.point.x * rect.width,
                        y: rect.minY + jp.point.y * rect.height
                    )
                }

                let connections: [(JointPoint.JointType, JointPoint.JointType)] = [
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
                JointHandle(
                    joint: $joint,
                    imageSize: imageSize,
                    viewSize: viewSize
                )
            }
        }
    }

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
