//
//  StationHeroCard.swift
//  ilovemusic-ios
//

import SwiftUI

/// The channel row at the top of the list, laid out like the site's channel row:
/// the brand tile on the left, the channel in its own official colour behind it.
struct StationHeroCard: View {
    let station: Station

    @Environment(RadioPlayer.self) private var player

    private var isCurrent: Bool {
        player.station?.id == station.id
    }

    private var isPlaying: Bool {
        isCurrent && player.isPlaying
    }

    var body: some View {
        Button(action: playPause) {
            HStack(spacing: 14) {
                StationTileView(station: station, cornerRadius: 12)
                    .frame(width: 96, height: 96)
                    .shadow(color: .black.opacity(0.22), radius: 8, x: 0, y: 3)

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 5) {
                        EqualizerBars(isAnimating: isPlaying,
                                      barCount: 3,
                                      color: station.onBrandColor,
                                      barWidth: 2,
                                      maxHeight: 8)
                        Text(isPlaying ? "JETZT LÄUFT" : "JETZT LIVE")
                            .font(.system(size: 10, weight: .heavy))
                            .tracking(1.4)
                    }
                    .opacity(0.75)

                    Text(station.name)
                        .font(.system(size: 17, weight: .heavy, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)

                    Text(station.tagline)
                        .font(.system(size: 11))
                        .opacity(0.72)
                        .lineLimit(2)
                }
                .foregroundStyle(station.onBrandColor)

                Spacer(minLength: 4)

                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(station.onBrandColor)
                    .contentTransition(.symbolEffect(.replace))
                    .symbolEffect(.bounce, value: isPlaying)
                    .frame(width: 42, height: 42)
                    .background(station.onBrandColor.opacity(0.16), in: Circle())
            }
            .padding(12)
            .background(station.brandColor)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.8)
            }
            .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(station.name), \(station.tagline)")
    }

    private func playPause() {
        Haptics.soft()
        if isCurrent {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                player.togglePlayPause()
            }
        } else {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                player.play(station)
            }
        }
    }
}

#Preview {
    StationHeroCard(station: StationCatalog.featured)
        .padding()
        .environment(RadioPlayer())
}
