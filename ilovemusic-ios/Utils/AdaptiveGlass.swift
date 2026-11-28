//
//  AdaptiveGlass.swift
//  ilovemusic-ios
//

import SwiftUI

/// Applies the Liquid Glass effect, but falls back to a solid surface when
/// "Reduce Transparency" is turned on in Accessibility settings.
private struct AdaptiveGlassModifier<S: Shape>: ViewModifier {
    let shape: S

    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    func body(content: Content) -> some View {
        if reduceTransparency {
            content
                .background(Color(uiColor: .secondarySystemBackground), in: shape)
                .overlay(shape.stroke(Color.primary.opacity(0.1), lineWidth: 1))
        } else {
            content
                .glassEffect(.regular, in: shape)
        }
    }
}

extension View {
    func adaptiveGlass<S: Shape>(in shape: S) -> some View {
        modifier(AdaptiveGlassModifier(shape: shape))
    }
}
