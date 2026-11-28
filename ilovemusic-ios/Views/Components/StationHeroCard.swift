//
//  StationHeroCard.swift
//  ilovemusic-ios
//

import SwiftUI

/// The large "on air" card at the top of the station list.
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
            ZStack(alignment: .bottomLeading) {
                StationArtwork(station: station, cornerRadius: 28)
                    .frame(height: 176)

                LinearGradient(colors: [.clear, .black.opacity(0.7)],
                               startPoint: .center,
                               endPoint: .bottom)
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .allowsHitTesting(false)

                HStack(alignment: .bottom, spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(.white)
                                .frame(width: 6, height: 6)
                            Text(isPlaying ? "JETZT LÄUFT" : "JETZT LIVE")
                                .font(.caption2.weight(.bold))
                                .tracking(1.1)
                                .foregroundStyle(.white.opacity(0.85))
                        }

                        Text(station.name)
                            .font(.title3.weight(.bold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)

                        Text(station.subtitle)
                            .font(.footnote)
                            .foregroundStyle(.white.opacity(0.75))
                            .lineLimit(1)
                    }

                    Spacer(minLength: 8)

                    Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.white)
                        .contentTransition(.symbolEffect(.replace))
                        .frame(width: 46, height: 46)
                        .glassEffect(.regular.interactive(), in: Circle())
                }
                .padding(16)
            }
            .frame(height: 176)
            .contentShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(station.name), \(station.subtitle)")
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
