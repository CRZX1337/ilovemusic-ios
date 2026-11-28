//
//  EqualizerBars.swift
//  ilovemusic-ios
//

import SwiftUI

/// Animated bars that show that audio is running.
struct EqualizerBars: View {
    var isAnimating: Bool
    var barCount: Int = 4
    var color: Color = .white
    var barWidth: CGFloat = 3
    var maxHeight: CGFloat = 16

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var phase = false

    private let patterns: [CGFloat] = [0.55, 1.0, 0.7, 0.9, 0.6, 0.85, 0.75, 0.95]
    private let speeds: [Double] = [0.42, 0.31, 0.5, 0.36, 0.46, 0.29, 0.55, 0.4]

    var body: some View {
        HStack(alignment: .bottom, spacing: 2.5) {
            ForEach(0..<barCount, id: \.self) { index in
                Capsule(style: .continuous)
                    .fill(color)
                    .frame(width: barWidth, height: height(for: index))
                    .animation(.easeInOut(duration: speeds[index % speeds.count])
                        .repeatForever(autoreverses: true), value: phase)
            }
        }
        .frame(height: maxHeight, alignment: .bottom)
        .opacity(isAnimating ? 1 : 0.4)
        .onAppear { phase = isAnimating && !reduceMotion }
        .onChange(of: isAnimating) { _, newValue in
            phase = newValue && !reduceMotion
        }
        .accessibilityHidden(true)
    }

    private func height(for index: Int) -> CGFloat {
        let factor = phase ? patterns[index % patterns.count] : 0.3
        return max(barWidth, maxHeight * factor)
    }
}

#Preview {
    HStack(spacing: 24) {
        EqualizerBars(isAnimating: true)
        EqualizerBars(isAnimating: true, barCount: 3, color: .pink, barWidth: 4, maxHeight: 24)
        EqualizerBars(isAnimating: false)
    }
    .padding()
    .background(.black)
}
