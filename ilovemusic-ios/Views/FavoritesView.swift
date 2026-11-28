//
//  FavoritesView.swift
//  ilovemusic-ios
//

import SwiftUI

struct FavoritesView: View {
    @Environment(RadioPlayer.self) private var player

    private let columns = [GridItem(.adaptive(minimum: 148, maximum: 240), spacing: 16)]

    var body: some View {
        NavigationStack {
            Group {
                if player.favoriteStations.isEmpty {
                    ContentUnavailableView {
                        Label("Keine Favoriten", systemImage: "heart")
                    } description: {
                        Text("Tippe bei einem Sender auf das Herz, um ihn hier zu sammeln.")
                    }
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 20) {
                            ForEach(player.favoriteStations) { station in
                                StationCard(station: station)
                            }
                        }
                        .padding(20)
                    }
                    .scrollIndicators(.hidden)
                }
            }
            .navigationTitle("Favoriten")
        }
    }
}

#Preview {
    FavoritesView()
        .environment(RadioPlayer())
}
