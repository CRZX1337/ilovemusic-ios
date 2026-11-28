//
//  AirPlayRouteButton.swift
//  ilovemusic-ios
//

import AVKit
import SwiftUI

/// The system route picker, which opens the AirPlay menu.
struct AirPlayRouteButton: UIViewRepresentable {
    var tint: UIColor = .white

    func makeUIView(context: Context) -> AVRoutePickerView {
        let picker = AVRoutePickerView()
        picker.tintColor = tint
        picker.activeTintColor = tint
        picker.prioritizesVideoDevices = false
        return picker
    }

    func updateUIView(_ uiView: AVRoutePickerView, context: Context) {
        uiView.tintColor = tint
        uiView.activeTintColor = tint
        uiView.prioritizesVideoDevices = false
    }
}
