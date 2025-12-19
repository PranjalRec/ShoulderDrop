//
//  JointHandle.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 18/12/25.
//

import SwiftUI

struct JointHandle: View {

    @Binding var joint: JointPoint
    let imageSize: CGSize
    let viewSize: CGSize

    var body: some View {

        let rect = aspectFitRect(imageSize: imageSize, viewSize: viewSize)

        let actualPosition = CGPoint(
            x: rect.minX + joint.point.x * rect.width,
            y: rect.minY + joint.point.y * rect.height
        )

        Circle()
            .fill(Color.cyan)
            .frame(width: 18, height: 18)
            .position(actualPosition)
            .gesture(
                DragGesture()
                    .onChanged { gesture in

                        // Convert screen drag → normalized position
                        let newX = (gesture.location.x - rect.minX) / rect.width
                        let newY = (gesture.location.y - rect.minY) / rect.height

                        joint.point = CGPoint(
                            x: min(max(newX, 0), 1),
                            y: min(max(newY, 0), 1)
                        )
                    }
            )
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
