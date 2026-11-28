//
//  StationTileView.swift
//  ilovemusic-ios
//

import SwiftUI

/// The official 1:1 station graphic, clipped to a rounded square.
struct StationTileView: View {
    let station: Station
    var cornerRadius: CGFloat = 14

    var body: some View {
        GeometryReader { proxy in
            Group {
                if let image = StationImages.tile(for: station) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    generatedTile
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.8)
        }
    }

    /// The "Top 100" channels have no square logo on ilovemusic.de, so their tile is
    /// drawn in the official channel colour, in the flat, heavy style of the site.
    private var generatedTile: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)

            ZStack {
                station.brandColor

                VStack(spacing: side * 0.015) {
                    Text("TOP")
                        .font(.system(size: side * 0.2, weight: .black, design: .rounded))
                    Text("100")
                        .font(.system(size: side * 0.2, weight: .black, design: .rounded))
                    Text(station.shortName)
                        .font(.system(size: side * 0.075, weight: .heavy, design: .rounded))
                        .tracking(0.6)
                        .lineLimit(1)
                        .minimumScaleFactor(0.4)
                        .padding(.top, side * 0.03)
                }
                .foregroundStyle(station.onBrandColor)
                .padding(side * 0.06)
            }
        }
    }
}

#Preview {
    HStack(spacing: 12) {
        StationTileView(station: StationCatalog.all[0])
            .frame(width: 120, height: 120)
        StationTileView(station: StationCatalog.all[1])
            .frame(width: 120, height: 120)
        StationTileView(station: StationCatalog.all[9])
            .frame(width: 120, height: 120)
    }
    .padding()
}
