//
//  StationsView.swift
//  ilovemusic-ios
//

import SwiftUI

/// All channels of I Love Music: the official wordmark in the bar, a live channel row,
/// the genre filter and the grid of official brand tiles.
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
                        Text(selectedGenre?.rawValue.uppercased() ?? "ALLE CHANNELS")
                            .font(.system(size: 13, weight: .heavy))
                            .tracking(1.2)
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
            .navigationTitle("Sender")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    BrandWordmark(height: 15)
                }
            }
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
            Text(title.uppercased())
                .font(.system(size: 12, weight: .heavy))
                .tracking(0.6)
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background {
                    if isSelected {
                        Capsule().fill(Brand.pink)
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
