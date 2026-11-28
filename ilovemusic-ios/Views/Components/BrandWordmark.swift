//
//  BrandWordmark.swift
//  ilovemusic-ios
//

import SwiftUI
import UIKit

/// The official I LOVE MUSIC wordmark, tinted by the surrounding foreground style.
struct BrandWordmark: View {
    var height: CGFloat = 18

    private var hasAsset: Bool {
        UIImage(named: Brand.wordmark) != nil
    }

    var body: some View {
        Group {
            if hasAsset {
                Image(Brand.wordmark)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
            } else {
                Text("I LOVE MUSIC")
                    .font(.system(size: height * 0.82, weight: .heavy))
                    .tracking(0.4)
                    .lineLimit(1)
            }
        }
        .frame(height: height)
        .accessibilityLabel("I Love Music")
    }
}

#Preview {
    VStack(spacing: 20) {
        BrandWordmark(height: 24)
        BrandWordmark(height: 40)
            .foregroundStyle(Brand.pink)
    }
    .padding()
}
