//
//  Station.swift
//  ilovemusic-ios
//

import SwiftUI

// MARK: - Genre

enum Genre: String, CaseIterable, Identifiable, Hashable {
    case charts = "Charts"
    case dance = "Dance"
    case hiphop = "Hip Hop"
    case rap = "Deutschrap"
    case chill = "Chill"
    case party = "Party"
    case retro = "Retro"
    case rock = "Rock"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .charts:
            return "chart.line.uptrend.xyaxis"
        case .dance:
            return "bolt.fill"
        case .hiphop:
            return "music.mic"
        case .rap:
            return "microphone.fill"
        case .chill:
            return "leaf.fill"
        case .party:
            return "party.popper.fill"
        case .retro:
            return "clock.arrow.circlepath"
        case .rock:
            return "guitars.fill"
        }
    }
}

// MARK: - Palette

/// Duotone palettes used for the generated artwork of every station.
enum StationPalette: Hashable {
    case magenta
    case aurora
    case sunset
    case ocean
    case lime
    case candy
    case midnight
    case ember
    case mint
    case gold

    var colors: [Color] {
        switch self {
        case .magenta:
            return [Color(red: 0.94, green: 0.16, blue: 0.55), Color(red: 0.34, green: 0.05, blue: 0.55)]
        case .aurora:
            return [Color(red: 0.25, green: 0.78, blue: 0.86), Color(red: 0.13, green: 0.13, blue: 0.55)]
        case .sunset:
            return [Color(red: 0.98, green: 0.56, blue: 0.22), Color(red: 0.66, green: 0.10, blue: 0.34)]
        case .ocean:
            return [Color(red: 0.18, green: 0.60, blue: 0.86), Color(red: 0.04, green: 0.15, blue: 0.42)]
        case .lime:
            return [Color(red: 0.70, green: 0.86, blue: 0.22), Color(red: 0.08, green: 0.42, blue: 0.36)]
        case .candy:
            return [Color(red: 0.99, green: 0.45, blue: 0.72), Color(red: 0.44, green: 0.16, blue: 0.78)]
        case .midnight:
            return [Color(red: 0.32, green: 0.36, blue: 0.66), Color(red: 0.05, green: 0.06, blue: 0.18)]
        case .ember:
            return [Color(red: 0.96, green: 0.32, blue: 0.16), Color(red: 0.36, green: 0.03, blue: 0.14)]
        case .mint:
            return [Color(red: 0.36, green: 0.84, blue: 0.65), Color(red: 0.04, green: 0.36, blue: 0.45)]
        case .gold:
            return [Color(red: 0.98, green: 0.77, blue: 0.32), Color(red: 0.55, green: 0.22, blue: 0.05)]
        }
    }

    var accent: Color {
        colors.first ?? Color.pink
    }
}

// MARK: - Station

struct Station: Identifiable, Hashable {
    /// Radiohost mount name, e.g. `ilm_iloveradio`.
    let id: String
    let name: String
    let subtitle: String
    let genre: Genre
    let symbol: String
    let palette: StationPalette

    /// Every I Love Music stream resolves through the same HTTPS redirector, which
    /// forwards to a signed `radiohost.de` edge server on every request.
    var streamURL: URL {
        URL(string: "https://play.ilovemusic.de/\(id)/mp3-192/")
            ?? URL(string: "https://play.ilovemusic.de/ilm_iloveradio/mp3-192/")!
    }

    /// The station name without the heart glyph, e.g. "HIP HOP".
    var shortName: String {
        name
            .replacingOccurrences(of: "I♥", with: "")
            .trimmingCharacters(in: .whitespaces)
    }
}
