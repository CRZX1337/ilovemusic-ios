//
//  RootView.swift
//  ilovemusic-ios
//

import SwiftUI

/// The app shell: a Liquid Glass tab bar with a persistent mini player in the
/// tab view's bottom accessory, which expands into the full player.
struct RootView: View {
    @Environment(RadioPlayer.self) private var player

    @Namespace private var playerNamespace
    @State private var selectedTab = 0
    @State private var isPlayerExpanded = false

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                Tab("Sender", systemImage: "dot.radiowaves.left.and.right", value: 0) {
                    StationsView()
                }

                Tab("Favoriten", systemImage: "heart", value: 1) {
                    FavoritesView()
                }

                Tab("Info", systemImage: "info.circle", value: 2) {
                    AboutView()
                }
            }
            .tabBarMinimizeBehavior(.onScrollDown)
            .tabViewBottomAccessory {
                MiniPlayerView(namespace: playerNamespace, isExpanded: $isPlayerExpanded)
            }

            if isPlayerExpanded, player.station != nil {
                FullPlayerView(namespace: playerNamespace, isExpanded: $isPlayerExpanded)
                    .transition(.opacity)
                    .zIndex(2)
            }
        }
        .tint(Brand.pink)
        .overlay(alignment: .top) { errorBanner }
    }

    private var errorBanner: some View {
        VStack {
            if let message = player.lastErrorMessage {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                    Text(message)
                        .font(.footnote)
                        .lineLimit(2)
                }
                .foregroundStyle(.primary)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .adaptiveGlass(in: Capsule())
                .padding(.horizontal, 20)
                .padding(.top, 4)
                .transition(.move(edge: .top).combined(with: .opacity))
            }

            Spacer(minLength: 0)
        }
        .padding(.top, 4)
        .animation(.smooth, value: player.lastErrorMessage)
        .allowsHitTesting(false)
    }
}

#Preview {
    RootView()
        .environment(RadioPlayer())
}
