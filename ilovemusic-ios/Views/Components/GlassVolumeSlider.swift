//
//  GlassVolumeSlider.swift
//  ilovemusic-ios
//

import SwiftUI

/// A glass-styled volume slider that follows the finger without a native slider chrome.
struct GlassVolumeSlider: View {
    @Binding var value: Double

    @State private var isDragging = false

    var body: some View {
        GeometryReader { proxy in
            let width = max(proxy.size.width, 1)
            let progress = min(max(value, 0), 1)
            let knob: CGFloat = isDragging ? 18 : 14

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(.white.opacity(0.18))
                    .frame(height: 6)

                Capsule()
                    .fill(.white.opacity(0.92))
                    .frame(width: max(6, width * progress), height: 6)

                Circle()
                    .fill(.white)
                    .frame(width: knob, height: knob)
                    .shadow(color: .black.opacity(0.3), radius: 3, y: 1)
                    .offset(x: max(0, min(width - knob, width * progress - knob / 2)))
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isDragging)
            }
            .frame(height: 26)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        if !isDragging {
                            isDragging = true
                        }
                        value = min(max(Double(gesture.location.x / width), 0), 1)
                    }
                    .onEnded { _ in
                        isDragging = false
                    }
            )
        }
        .frame(height: 26)
        .accessibilityElement()
        .accessibilityLabel("Lautstärke")
        .accessibilityValue("\(Int((min(max(value, 0), 1)) * 100)) Prozent")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment:
                value = min(1, value + 0.1)
            case .decrement:
                value = max(0, value - 0.1)
            @unknown default:
                break
            }
        }
    }
}

#Preview {
    GlassVolumeSlider(value: .constant(0.6))
        .padding()
        .background(.black)
}
