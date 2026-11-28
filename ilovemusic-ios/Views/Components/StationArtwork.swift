//
//  StationArtwork.swift
//  ilovemusic-ios
//

import SwiftUI

/// Generated artwork for a station: a duotone gradient card with the station's glyph
/// and name. There are no bitmap covers for the streams, so this is the cover art.
struct StationArtwork: View {
    let station: Station
    var cornerRadius: CGFloat = 20
    var showsSymbol: Bool = true

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)

            ZStack {
                LinearGradient(colors: station.palette.colors,
                               startPoint: .topLeading,
                               endPoint: .bottomTrailing)

                Circle()
                    .fill(Color.white.opacity(0.22))
                    .frame(width: side * 0.9, height: side * 0.9)
                    .blur(radius: max(1, side * 0.18))
                    .offset(x: -side * 0.28, y: -side * 0.3)

                Circle()
                    .fill(Color.black.opacity(0.18))
                    .frame(width: side * 0.8, height: side * 0.8)
                    .blur(radius: max(1, side * 0.22))
                    .offset(x: side * 0.3, y: side * 0.32)

                if showsSymbol {
                    Image(systemName: station.symbol)
                        .font(.system(size: max(10, side * 0.26), weight: .semibold))
                        .foregroundStyle(.white.opacity(0.92))
                }

                VStack {
                    Spacer()
                    HStack {
                        Text(station.shortName)
                            .font(.system(size: max(8, side * 0.085), weight: .heavy, design: .rounded))
                            .tracking(0.4)
                            .foregroundStyle(.white.opacity(0.92))
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                        Spacer(minLength: 0)
                    }
                    .padding(max(4, side * 0.08))
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

#Preview {
    ScrollView {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 16)], spacing: 16) {
            ForEach(StationCatalog.all.prefix(6)) { station in
                StationArtwork(station: station)
                    .aspectRatio(1, contentMode: .fit)
            }
        }
        .padding()
    }
}
