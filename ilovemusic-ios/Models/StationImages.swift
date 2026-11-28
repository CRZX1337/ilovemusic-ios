//
//  StationImages.swift
//  ilovemusic-ios
//

import UIKit

/// Loads the official station artwork that ships in the app bundle.
///
/// The tiles are the broadcaster's own 1:1 brand graphics, stored in `Resources/`
/// as `tile_<mount>`. The three "Top 100" channels have no square logo on the
/// website, so they fall back to a generated tile.
enum StationImages {

    private static var cache: [String: UIImage] = [:]

    static let fileExtensions = ["jpg", "png", "gif"]

    static func tile(for station: Station) -> UIImage? {
        if let cached = cache[station.id] {
            return cached
        }

        for fileExtension in fileExtensions {
            guard let url = Bundle.main.url(forResource: "tile_\(station.id)",
                                            withExtension: fileExtension),
                  let image = UIImage(contentsOfFile: url.path) else { continue }
            cache[station.id] = image
            return image
        }

        return nil
    }
}
