//
//  ContentView.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 17/12/25.
//

import SwiftUI

struct ContentView: View {

    @StateObject private var vm = CameraViewModel()

    var body: some View {
        ZStack {

            // MARK: - Captured Image Mode
            if let image = vm.capturedImage {

                GeometryReader { geo in
                    ZStack(alignment: .topLeading) {

                        // MARK: - Captured Image
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(
                                width: geo.size.width,
                                height: geo.size.height
                            )
                            .overlay(
                                EditableSkeletonOverlay(
                                    joints: $vm.joints,
                                    imageSize: image.size,
                                    viewSize: geo.size,
                                    shoulderResult: vm.shoulderDropResult
                                )
                                .environmentObject(vm)
                            )

                        // MARK: - Back Button
                        Button {
                            vm.resetCapture()
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.title2)
                                .foregroundColor(.white)
                                .padding(12)
                                .background(Color.black.opacity(0.6))
                                .clipShape(Circle())
                        }
                        .padding(.top, 60)
                        .padding(.leading, 16)

                        // MARK: - Posture Results Panel
                        VStack(alignment: .leading, spacing: 8) {

                            if let result = vm.shoulderDropResult {
                                postureRow(
                                    title: "Shoulder Drop",
                                    value: "\(String(format: "%.2f", result.angle))°",
                                    severity: result.severity.rawValue
                                )
                            }

                            if let angle = vm.headTiltAngle {
                                postureRow(
                                    title: "Head Tilt",
                                    value: "\(String(format: "%.2f", angle))°"
                                )
                            }

                            if let rotation = vm.headRotation {
                                postureRow(
                                    title: "Head Rotation",
                                    value: rotation.rawValue
                                )
                            }

                            if let angle = vm.trunkLeanAngle {
                                postureRow(
                                    title: "Trunk Lean",
                                    value: "\(String(format: "%.2f", angle))°"
                                )
                            }

                            if let angle = vm.pelvicTiltAngle {
                                postureRow(
                                    title: "Pelvic Tilt",
                                    value: "\(String(format: "%.2f", angle))°"
                                )
                            }

                            if let knee = vm.kneeAlignment {
                                postureRow(
                                    title: "Knee Alignment",
                                    value: knee.rawValue
                                )
                            }
                        }
                        .padding(16)
                        .background(Color.black.opacity(0.65))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .foregroundColor(.white)
                        .padding(.bottom, 30)
                        .frame(maxHeight: .infinity, alignment: .bottom)
                    }
                }
                .ignoresSafeArea()

            } else {

                // MARK: - Camera Preview Mode
                CameraPreview(session: vm.getSession())
                    .ignoresSafeArea()

                VStack {
                    Spacer()
                    Button {
                        vm.takePhoto()
                    } label: {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 70, height: 70)
                            .overlay(
                                Circle()
                                    .stroke(Color.black, lineWidth: 2)
                            )
                    }
                    .padding(.bottom, 30)
                }
            }
        }
        .onAppear { vm.startSession() }
        .onDisappear { vm.stopSession() }
    }

    // MARK: - Reusable Row
    private func postureRow(
        title: String,
        value: String,
        severity: String? = nil
    ) -> some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .bold()
            Spacer()
            Text(value)
            if let severity {
                Text("• \(severity)")
            }
        }
    }
}
