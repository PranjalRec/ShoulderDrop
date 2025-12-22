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

            // MARK: - IMAGE CAPTURED MODE
            if let image = vm.capturedImage {

                GeometryReader { geo in
                    ZStack {

                        // Display captured image
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(width: geo.size.width,
                                   height: geo.size.height)

                            // MARK: - USE DIFFERENT OVERLAY FOR LATERAL VIEW
                            .overlay(
                                Group {
                                    if vm.orientation == .lateral {
                                        LateralSkeletonOverlay(
                                            joints: $vm.joints,
                                            imageSize: image.size,
                                            viewSize: geo.size
                                        )
                                    } else {
                                        EditableSkeletonOverlay(
                                            joints: $vm.joints,
                                            imageSize: image.size,
                                            viewSize: geo.size,
                                            shoulderResult: vm.shoulderDropResult
                                        )
                                    }
                                }
                            )

                        // MARK: - TOP BAR (BACK + PICKER)
                        VStack(spacing: 12) {

                            HStack {
                                Button {
                                    vm.resetCapture()
                                } label: {
                                    Image(systemName: "chevron.left")
                                        .font(.title3)
                                        .foregroundColor(.white)
                                        .padding()
                                        .background(Color.black.opacity(0.6))
                                        .clipShape(Circle())
                                }
                                Spacer()
                            }
                            .padding(.horizontal)

                            // View Picker
                            Picker("View", selection: Binding(
                                get: { vm.orientation },
                                set: { vm.switchOrientation(to: $0) }
                            )) {
                                Text("Front").tag(CameraViewModel.ViewOrientation.anterior)
                                Text("Back").tag(CameraViewModel.ViewOrientation.posterior)
                                Text("Side").tag(CameraViewModel.ViewOrientation.lateral)
                            }
                            .pickerStyle(.segmented)
                            .padding(.horizontal, 40)

                            Spacer()
                        }
                        .padding(.top, 60)

                        // MARK: - RESULTS PANEL
                        resultsPanel
                            .padding(.bottom, 25)
                            .frame(maxHeight: .infinity, alignment: .bottom)
                    }
                }
                .ignoresSafeArea()

            } else {

                // MARK: - LIVE CAMERA MODE
                CameraPreview(session: vm.getSession())
                    .ignoresSafeArea()

                VStack {
                    Spacer()
                    Button { vm.takePhoto() } label: {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 70, height: 70)
                            .overlay(Circle().stroke(Color.black, lineWidth: 2))
                    }
                    .padding(.bottom, 30)
                }
            }
        }
        .onAppear { vm.startSession() }
        .onDisappear { vm.stopSession() }
    }


    // MARK: - RESULTS PANEL
    private var resultsPanel: some View {

        VStack(alignment: .leading, spacing: 10) {

            
            // FRONT / BACK MODE
            if vm.orientation != .lateral {

                if let s = vm.shoulderDropResult {
                    postureRow(title: "Shoulder Drop",
                               value: "\(String(format: "%.2f", s.angle))°",
                               severity: s.severity.rawValue)
                }

                if let t = vm.trunkLeanAngle {
                    postureRow(title: "Trunk Lean",
                               value: "\(String(format: "%.2f", t))°")
                }

                if let p = vm.pelvicTiltAngle {
                    postureRow(title: "Pelvic Tilt",
                               value: "\(String(format: "%.2f", p))°")
                }

                if let k = vm.kneeAlignment {
                    postureRow(title: "Knee Alignment",
                               value: k.rawValue)
                }

                if vm.orientation == .anterior {
                    if let ht = vm.headTiltAngle {
                        postureRow(title: "Head Tilt",
                                   value: "\(String(format: "%.2f", ht))°")
                    }

                    if let hr = vm.headRotation {
                        postureRow(title: "Head Rotation",
                                   value: hr.rawValue)
                    }
                }
            }
            // LATERAL MODE
            if vm.orientation == .lateral {

                ForEach(LateralMetric.allCases, id: \.self) { metric in
                    if let value = vm.lateralResults[metric] {
                        postureRow(
                            title: metric.rawValue,
                            value: "\(String(format: "%.2f", value))°"
                        )
                    }
                }
            }
        }
        .padding(16)
        .background(Color.black.opacity(0.65))
        .foregroundColor(.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - SINGLE ROW
    private func postureRow(
        title: String,
        value: String,
        severity: String? = nil
    ) -> some View {
        HStack {
            Text(title).bold()
            Spacer()
            Text(value)
            if let s = severity { Text("• \(s)") }
        }
    }
}
