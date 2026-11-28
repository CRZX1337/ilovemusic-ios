//
//  NowPlayingArtwork.swift
//  ilovemusic-ios
//

import SwiftUI
import UIKit

/// The artwork the Lock Screen and Control Center show: the official channel tile.
enum NowPlayingArtwork {

    static func image(for station: Station, size: CGFloat = 640) -> UIImage {
        if let tile = StationImages.tile(for: station) {
            return tile
        }
        return generatedTile(for: station, size: size)
    }

    /// Only the "Top 100" channels need one, because ilovemusic.de has no square
    /// logo for them either.
    private static func generatedTile(for station: Station, size: CGFloat) -> UIImage {
        let bounds = CGRect(x: 0, y: 0, width: size, height: size)
        let renderer = UIGraphicsImageRenderer(size: bounds.size)

        return renderer.image { context in
            UIColor(station.brandColor).setFill()
            context.fill(bounds)

            let paragraph = NSMutableParagraphStyle()
            paragraph.alignment = .center

            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: size * 0.09, weight: .heavy),
                .foregroundColor: UIColor(station.onBrandColor),
                .paragraphStyle: paragraph
            ]

            let text = station.name as NSString
            let textSize = text.size(withAttributes: attributes)
            let textRect = CGRect(x: 0,
                                  y: (size - textSize.height) / 2,
                                  width: size,
                                  height: textSize.height)
            text.draw(in: textRect, withAttributes: attributes)
        }
    }
}
