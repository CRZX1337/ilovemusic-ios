//
//  StationsView.swift
//  ilovemusic-ios
//

import SwiftUI

/// All stations of I Love Music: a live hero card, a genre filter and the station grid.
struct StationsView: View {
    @Environment(RadioPlayer.self) private var player

    @State private var selectedGenre: Genre?

    private let columns = [GridItem(.adaptive(minimum: 148, maximum: 240), spacing: 16)]

    private var filteredStations: [Station] {
        guard let selectedGenre else { return StationCatalog.all }
        return StationCatalog.stations(in: selectedGenre)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 22) {
                    StationHeroCard(station: StationCatalog.featured)

                    genreStrip

                    HStack(alignment: .firstTextBaseline) {
                        Text(selectedGenre?.rawValue ?? "Alle Sender")
                            .font(.title3.weight(.semibold))
                        Spacer(minLength: 8)
                        Text("\(filteredStations.count)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 4)

                    LazyVGrid(columns: columns, spacing: 20) {
                        ForEach(filteredStations) { station in
                            StationCard(station: station)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 6)
                .padding(.bottom, 32)
            }
            .scrollIndicators(.hidden)
            .navigationTitle("I Love Music")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var genreStrip: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                GenreChip(title: "Alle", isSelected: selectedGenre == nil) {
                    withAnimation(.snappy) { selectedGenre = nil }
                }

                ForEach(Genre.allCases) { genre in
                    GenreChip(title: genre.rawValue, isSelected: selectedGenre == genre) {
                        Haptics.selection()
                        withAnimation(.snappy) { selectedGenre = genre }
                    }
                }
            }
            .padding(.horizontal, 4)
            .padding(.vertical, 2)
        }
        .scrollIndicators(.hidden)
    }
}

private struct GenreChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(isSelected ? .semibold : .regular))
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background {
                    if isSelected {
                        Capsule().fill(Color.pink)
                    } else {
                        Capsule().fill(Color(uiColor: .secondarySystemFill))
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    StationsView()
        .environment(RadioPlayer())
}
