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
        let rect = aspectFitRect(
            imageSize: imageSize,
            viewSize: viewSize
        )

        ZStack {

            // MARK: - Skeleton Lines
            Canvas { context, _ in

                func map(_ joint: JointPoint) -> CGPoint {
                    CGPoint(
                        x: rect.minX + joint.point.x * rect.width,
                        y: rect.minY + joint.point.y * rect.height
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
                    if let j1 = joints.first(where: { $0.type == a }),
                       let j2 = joints.first(where: { $0.type == b }) {

                        var path = Path()
                        path.move(to: map(j1))
                        path.addLine(to: map(j2))
                        context.stroke(path, with: .color(.white), lineWidth: 2)
                    }
                }
            }

            // MARK: - Draggable Handles
            ForEach($joints) { $joint in
                JointHandle(
                    joint: $joint,
                    imageRect: rect
                )
            }
        }
    }

    // MARK: - Aspect Fit Rect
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
