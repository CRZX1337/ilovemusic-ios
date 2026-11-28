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
                    .ignoresSafeArea()

                if let station = player.station {
                    content(for: station)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }

    // MARK: - Layout

    /// Everything except the artwork is fixed height; the artwork takes whatever is left,
    /// stays square and shrinks on small screens instead of pushing the header off-screen.
    private func content(for station: Station) -> some View {
        VStack(spacing: 0) {
            header(for: station)

            artwork(for: station)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            titles(for: station)

            liveStrip(for: station)

            volumeRow
                .padding(.top, 10)

            controls(for: station)
                .padding(.top, 14)

            footer
                .padding(.top, 8)
        }
        .padding(.horizontal, 24)
        .padding(.top, 4)
        .padding(.bottom, 2)
    }

    /// The cover of the running track, or the channel tile while nothing is known yet.
    private func artwork(for station: Station) -> some View {
        Color.clear
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                Group {
                    if let cover = player.coverImage {
                        Image(uiImage: cover)
                            .resizable()
                            .scaledToFill()
                    } else {
                        StationTileView(station: station, cornerRadius: 24)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: .black.opacity(0.4), radius: 24, x: 0, y: 12)
            .matchedGeometryEffect(id: "artwork", in: namespace)
    }

    /// The channel artwork, blurred and darkened — the way ilovemusic.de puts the
    /// current cover behind the page.
    private var backdrop: some View {
        ZStack {
            Color.black

            if let station = player.station {
                GeometryReader { proxy in
                    Group {
                        if let image = player.coverImage ?? StationImages.tile(for: station) {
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

            VStack(spacing: 3) {
                BrandWordmark(height: 12)
                Text(station.name)
                    .font(.system(size: 9, weight: .semibold))
                    .tracking(1.4)
                    .foregroundStyle(.white.opacity(0.55))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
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
        VStack(spacing: 4) {
            Text(player.currentTrackTitle)
                .font(.title3.weight(.bold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.65)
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
                          maxHeight: 12)

            Text(player.isBuffering ? "LÄDT" : "LIVE")
                .font(.system(size: 10, weight: .heavy))
                .tracking(1.3)
                .foregroundStyle(.white.opacity(0.75))

            Spacer(minLength: 0)

            Text("MP3 · 192 kbit/s")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.white.opacity(0.45))
        }
        .padding(.top, 10)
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
        GlassEffectContainer(spacing: 24) {
            HStack(spacing: 24) {
                glassControlButton(systemName: "backward.fill", size: 18, glassID: "previous") {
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
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundStyle(station.onBrandColor)
                        .contentTransition(.symbolEffect(.replace))
                        .symbolEffect(.bounce, value: player.isPlaying)
                        .frame(width: 72, height: 72)
                }
                .tint(station.brandColor)
                .buttonStyle(.glassProminent)
                .buttonBorderShape(.circle)
                .glassEffectID("playback", in: namespace)
                .accessibilityLabel(player.isPlaying ? "Pause" : "Abspielen")

                glassControlButton(systemName: "forward.fill", size: 18, glassID: "next") {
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
                .frame(width: 54, height: 54)
        }
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
        .glassEffectID(glassID, in: namespace)
    }

    private var footer: some View {
        VStack(spacing: 3) {
            AirPlayRouteButton(tint: .white)
                .frame(width: 30, height: 30)
            Text("AirPlay")
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(.white.opacity(0.45))
        }
        .frame(maxWidth: .infinity)
    }
}
