//
//  StationCard.swift
//  ilovemusic-ios
//

import SwiftUI

/// One channel in the grid: the official brand tile, the channel name and its tagline.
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
                VStack(alignment: .leading, spacing: 8) {
                    StationTileView(station: station, cornerRadius: 14)
                        .aspectRatio(1, contentMode: .fit)
                        .overlay(alignment: .bottomLeading) {
                            if isPlaying {
                                liveBadge
                            }
                        }

                    VStack(alignment: .leading, spacing: 3) {
                        Text(station.name)
                            .font(.system(size: 14, weight: .heavy))
                            .tracking(-0.1)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)

                        HStack(spacing: 5) {
                            Circle()
                                .fill(station.accentColor)
                                .frame(width: 5, height: 5)

                            Text(station.tagline)
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(station.name), \(station.tagline)")
            .accessibilityHint(isPlaying ? "Doppeltippen zum Pausieren" : "Doppeltippen zum Abspielen")

            favoriteButton
        }
    }

    private var liveBadge: some View {
        HStack(spacing: 5) {
            EqualizerBars(isAnimating: true, barCount: 3, color: .white, barWidth: 2, maxHeight: 9)
            Text("LIVE")
                .font(.system(size: 9, weight: .heavy))
                .tracking(1)
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 5)
        .background(.black.opacity(0.55), in: Capsule())
        .padding(8)
    }

    private var favoriteButton: some View {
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
                .background(.black.opacity(0.32), in: Circle())
        }
        .buttonStyle(.plain)
        .padding(8)
        .accessibilityLabel(player.isFavorite(station) ? "Aus Favoriten entfernen" : "Zu Favoriten hinzufügen")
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
