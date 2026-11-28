//
//  NowPlayingArtwork.swift
//  ilovemusic-ios
//

import SwiftUI
import UIKit

/// Draws the artwork that the Lock Screen and Control Center show.
enum NowPlayingArtwork {

    static func image(for station: Station, size: CGFloat = 640) -> UIImage {
        let bounds = CGRect(x: 0, y: 0, width: size, height: size)
        let renderer = UIGraphicsImageRenderer(size: bounds.size)

        return renderer.image { context in
            let cgContext = context.cgContext

            let colors = station.palette.colors.map { UIColor($0).cgColor } as CFArray
            if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                         colors: colors,
                                         locations: [0, 1]) {
                cgContext.drawLinearGradient(gradient,
                                             start: .zero,
                                             end: CGPoint(x: bounds.maxX, y: bounds.maxY),
                                             options: [])
            }

            let symbolSize = size * 0.32
            let configuration = UIImage.SymbolConfiguration(pointSize: symbolSize, weight: .semibold)

            if let symbol = UIImage(systemName: "waveform", withConfiguration: configuration)?
                .withTintColor(UIColor.white.withAlphaComponent(0.9), renderingMode: .alwaysOriginal) {
                let origin = CGPoint(x: (size - symbol.size.width) / 2,
                                     y: size * 0.22)
                symbol.draw(at: origin)
            }

            let paragraph = NSMutableParagraphStyle()
            paragraph.alignment = .center

            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: size * 0.1, weight: .heavy),
                .foregroundColor: UIColor.white,
                .paragraphStyle: paragraph
            ]

            let text = station.name as NSString
            let textSize = text.size(withAttributes: attributes)
            let textRect = CGRect(x: 0,
                                  y: size * 0.66,
                                  width: size,
                                  height: textSize.height)
            text.draw(in: textRect, withAttributes: attributes)
        }
    }
}
