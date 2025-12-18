//
//  JointHandle.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 18/12/25.
//

import SwiftUI

struct JointHandle: View {

    @Binding var joint: JointPoint
    let imageRect: CGRect

    var body: some View {

        let viewPoint = CGPoint(
            x: imageRect.minX + joint.point.x * imageRect.width,
            y: imageRect.minY + joint.point.y * imageRect.height
        )

        Circle()
            .fill(Color.cyan)
            .frame(width: 16, height: 16)
            .position(viewPoint)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        updateJoint(from: value.location)
                    }
            )
    }

    private func updateJoint(from location: CGPoint) {

        let clampedX =
            min(max(location.x, imageRect.minX), imageRect.maxX)
        let clampedY =
            min(max(location.y, imageRect.minY), imageRect.maxY)

        joint.point = CGPoint(
            x: (clampedX - imageRect.minX) / imageRect.width,
            y: (clampedY - imageRect.minY) / imageRect.height
        )
    }
}
