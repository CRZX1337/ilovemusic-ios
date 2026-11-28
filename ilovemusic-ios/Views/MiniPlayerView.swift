//
//  MiniPlayerView.swift
//  ilovemusic-ios
//

import SwiftUI

/// The persistent mini player that lives in the tab view's bottom accessory.
struct MiniPlayerView: View {
    let namespace: Namespace.ID
    @Binding var isExpanded: Bool

    @Environment(RadioPlayer.self) private var player

    var body: some View {
        if let station = player.station {
            HStack(spacing: 10) {
                Button(action: expand) {
                    HStack(spacing: 10) {
                        Group {
                            if let cover = player.coverImage {
                                Image(uiImage: cover)
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                StationTileView(station: station, cornerRadius: 6)
                            }
                        }
                        .frame(width: 30, height: 30)
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .matchedGeometryEffect(id: "artwork", in: namespace)

                        VStack(alignment: .leading, spacing: 1) {
                            Text(player.currentTrackTitle)
                                .font(.subheadline.weight(.semibold))
                                .lineLimit(1)
                            Text(player.currentTrackArtist)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }

                        Spacer(minLength: 4)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Player öffnen")

                EqualizerBars(isAnimating: player.isPlaying,
                              barCount: 3,
                              color: station.accentColor,
                              barWidth: 2.5,
                              maxHeight: 12)

                Button {
                    Haptics.tap()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                        player.togglePlayPause()
                    }
                } label: {
                    Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 17, weight: .bold))
                        .contentTransition(.symbolEffect(.replace))
                        .symbolEffect(.bounce, value: player.isPlaying)
                        .frame(width: 34, height: 34)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(player.isPlaying ? "Pause" : "Abspielen")
            }
            .padding(.horizontal, 8)
        }
    }

    private func expand() {
        Haptics.soft()
        withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
            isExpanded = true
        }
    }
}
