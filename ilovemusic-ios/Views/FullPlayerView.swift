//
//  FullPlayerView.swift
//  ilovemusic-ios
//

import SwiftUI

/// The expanded player. It morphs out of the mini player with a shared
/// matched-geometry artwork and glass controls that morph inside one container.
struct FullPlayerView: View {
    let namespace: Namespace.ID
    @Binding var isExpanded: Bool

    @Environment(RadioPlayer.self) private var player
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                backdrop

                if let station = player.station {
                    content(for: station,
                            available: proxy.size,
                            insets: proxy.safeAreaInsets)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea()
    }

    // MARK: - Layout

    private func content(for station: Station, available: CGSize, insets: EdgeInsets) -> some View {
        let artworkSide = min(available.width - 56, max(140, available.height * 0.4))

        return VStack(spacing: 0) {
            header(for: station)

            Spacer(minLength: 10)

            StationTileView(station: station, cornerRadius: 30)
                .frame(width: artworkSide, height: artworkSide)
                .matchedGeometryEffect(id: "artwork", in: namespace)
                .shadow(color: .black.opacity(0.45), radius: 32, x: 0, y: 18)

            Spacer(minLength: 14)

            titles(for: station)

            liveStrip(for: station)

            volumeRow
                .padding(.top, 16)

            controls(for: station)
                .padding(.top, 20)

            Spacer(minLength: 10)

            footer
        }
        .padding(.horizontal, 26)
        .padding(.top, max(insets.top, 10))
        .padding(.bottom, max(insets.bottom, 12))
    }

    /// The channel's own artwork, blurred and darkened — the way ilovemusic.de puts the
    /// current cover behind the page.
    private var backdrop: some View {
        ZStack {
            Color.black

            if let station = player.station {
                GeometryReader { proxy in
                    Group {
                        if let image = StationImages.tile(for: station) {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                        } else {
                            station.brandColor
                        }
                    }
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .clipped()
                    .opacity(reduceTransparency ? 0.14 : 0.42)
                    .blur(radius: reduceTransparency ? 0 : 58)
                }

                LinearGradient(colors: [Color.black.opacity(0.2), Color.black.opacity(0.82)],
                               startPoint: .top,
                               endPoint: .bottom)
            }
        }
    }

    // MARK: - Sections

    private func header(for station: Station) -> some View {
        HStack {
            Button {
                Haptics.tap()
                withAnimation(.spring(response: 0.45, dampingFraction: 0.86)) {
                    isExpanded = false
                }
            } label: {
                Image(systemName: "chevron.down")
                    .font(.system(size: 15, weight: .bold))
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.glass)
            .buttonBorderShape(.circle)
            .accessibilityLabel("Player schließen")

            Spacer(minLength: 6)

            VStack(spacing: 4) {
                BrandWordmark(height: 13)
                Text(station.name)
                    .font(.system(size: 9, weight: .semibold))
                    .tracking(1.4)
                    .foregroundStyle(.white.opacity(0.55))
                    .lineLimit(1)
            }
            .foregroundStyle(.white)

            Spacer(minLength: 6)

            Button {
                Haptics.selection()
                withAnimation(.snappy) { player.toggleFavorite(station) }
            } label: {
                Image(systemName: player.isFavorite(station) ? "heart.fill" : "heart")
                    .font(.system(size: 15, weight: .bold))
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.glass)
            .buttonBorderShape(.circle)
            .accessibilityLabel(player.isFavorite(station) ? "Aus Favoriten entfernen" : "Zu Favoriten hinzufügen")
        }
    }

    private func titles(for station: Station) -> some View {
        VStack(spacing: 5) {
            Text(player.currentTrackTitle)
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .contentTransition(.interpolate)
                .animation(.smooth, value: player.currentTrackTitle)

            Text(player.currentTrackArtist)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.65))
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
    }

    private func liveStrip(for station: Station) -> some View {
        HStack(spacing: 8) {
            EqualizerBars(isAnimating: player.isPlaying,
                          barCount: 4,
                          color: .white,
                          barWidth: 2.5,
                          maxHeight: 13)

            Text(player.isBuffering ? "LÄDT" : "LIVE")
                .font(.system(size: 10, weight: .heavy))
                .tracking(1.3)
                .foregroundStyle(.white.opacity(0.75))

            Spacer(minLength: 0)

            Text("MP3 · 192 kbit/s")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.white.opacity(0.45))
        }
        .padding(.top, 14)
    }

    private var volumeRow: some View {
        HStack(spacing: 12) {
            Image(systemName: "speaker.fill")
                .font(.system(size: 11))
                .foregroundStyle(.white.opacity(0.55))

            GlassVolumeSlider(value: Binding(get: { player.volume },
                                             set: { player.volume = $0 }))

            Image(systemName: "speaker.wave.3.fill")
                .font(.system(size: 11))
                .foregroundStyle(.white.opacity(0.55))
        }
    }

    private func controls(for station: Station) -> some View {
        GlassEffectContainer(spacing: 26) {
            HStack(spacing: 26) {
                glassControlButton(systemName: "backward.fill", size: 19, glassID: "previous") {
                    Haptics.tap()
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        player.previousStation()
                    }
                }

                Button {
                    Haptics.soft()
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.72)) {
                        player.togglePlayPause()
                    }
                } label: {
                    Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundStyle(station.onBrandColor)
                        .contentTransition(.symbolEffect(.replace))
                        .symbolEffect(.bounce, value: player.isPlaying)
                        .frame(width: 78, height: 78)
                }
                .tint(station.brandColor)
                .buttonStyle(.glassProminent)
                .buttonBorderShape(.circle)
                .glassEffectID("playback", in: namespace)
                .accessibilityLabel(player.isPlaying ? "Pause" : "Abspielen")

                glassControlButton(systemName: "forward.fill", size: 19, glassID: "next") {
                    Haptics.tap()
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        player.nextStation()
                    }
                }
            }
        }
    }

    private func glassControlButton(systemName: String,
                                    size: CGFloat,
                                    glassID: String,
                                    action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: size, weight: .semibold))
                .frame(width: 58, height: 58)
        }
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
        .glassEffectID(glassID, in: namespace)
    }

    private var footer: some View {
        VStack(spacing: 5) {
            AirPlayRouteButton(tint: .white)
                .frame(width: 34, height: 34)
            Text("AirPlay")
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(.white.opacity(0.45))
        }
        .frame(maxWidth: .infinity)
    }
}
