//
//  StationCard.swift
//  ilovemusic-ios
//

import SwiftUI

/// One station in the grid: gradient artwork, name, tagline and a favourite toggle.
struct StationCard: View {
    let station: Station

    @Environment(RadioPlayer.self) private var player

    private var isCurrent: Bool {
        player.station?.id == station.id
    }

    private var isPlaying: Bool {
        isCurrent && player.isPlaying
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Button(action: playPause) {
                VStack(alignment: .leading, spacing: 7) {
                    StationArtwork(station: station, cornerRadius: 20)
                        .aspectRatio(1, contentMode: .fit)
                        .overlay(alignment: .bottomLeading) {
                            if isPlaying {
                                EqualizerBars(isAnimating: true, barCount: 4, color: .white, barWidth: 2.5, maxHeight: 13)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 6)
                                    .background(.black.opacity(0.3), in: Capsule())
                                    .padding(8)
                            }
                        }

                    Text(station.name)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)

                    Text(station.subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(station.name), \(station.subtitle)")
            .accessibilityHint(isPlaying ? "Doppeltippen zum Pausieren" : "Doppeltippen zum Abspielen")

            Button {
                Haptics.selection()
                withAnimation(.snappy) {
                    player.toggleFavorite(station)
                }
            } label: {
                Image(systemName: player.isFavorite(station) ? "heart.fill" : "heart")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.white)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: 26, height: 26)
                    .background(.black.opacity(0.28), in: Circle())
            }
            .buttonStyle(.plain)
            .padding(9)
            .accessibilityLabel(player.isFavorite(station) ? "Aus Favoriten entfernen" : "Zu Favoriten hinzufügen")
        }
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
    StationCard(station: StationCatalog.all[2])
        .frame(width: 170)
        .padding()
        .environment(RadioPlayer())
}
