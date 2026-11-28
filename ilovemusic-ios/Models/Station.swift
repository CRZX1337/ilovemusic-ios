//
//  Station.swift
//  ilovemusic-ios
//

import Foundation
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

// MARK: - Brand

/// Colours and assets of the ilovemusic.de brand.
enum Brand {
    /// The `pink` token of the site stylesheet.
    static let pink = Color(hex: "#FF00FF")

    /// The official wordmark, shipped as a template SVG so it adapts to light and dark.
    static let wordmark = "BrandLogo"
}

// MARK: - Station

struct Station: Identifiable, Hashable {
    /// Radiohost mount name, e.g. `ilm_iloveradio`.
    let id: String
    /// Channel number of the broadcaster's playlist endpoint, used for the live track.
    let channelID: String?
    /// Official channel name as published by ilovemusic.de, e.g. "I♥2 DANCE".
    let name: String
    /// Official channel description from the broadcaster's channel list.
    let tagline: String
    let genre: Genre
    /// Official channel colour: the `background-color` the website uses for this channel.
    let hexColor: String

    /// Every I Love Music stream resolves through the same HTTPS redirector, which
    /// forwards to a signed `radiohost.de` edge server on every request.
    var streamURL: URL {
        URL(string: "https://play.ilovemusic.de/\(id)/mp3-192/")
            ?? URL(string: "https://play.ilovemusic.de/ilm_iloveradio/mp3-192/")!
    }

    var brandColor: Color {
        Color(hex: hexColor)
    }

    /// Text and glyph colour with enough contrast on `brandColor`.
    var onBrandColor: Color {
        isLightBrandColor ? .black : .white
    }

    /// Accent that stays visible in both appearances (I LOVE RADIO's white would vanish).
    var accentColor: Color {
        isLightBrandColor ? Color.primary : brandColor
    }

    /// The station name without the heart glyph, e.g. "HIP HOP".
    var shortName: String {
        name
            .replacingOccurrences(of: "I♥", with: "")
            .trimmingCharacters(in: .whitespaces)
    }

    /// Perceived brightness of the official channel colour.
    var isLightBrandColor: Bool {
        let rgb = Color.components(fromHex: hexColor)
        let luminance = 0.2126 * Self.linear(rgb.red)
            + 0.7152 * Self.linear(rgb.green)
            + 0.0722 * Self.linear(rgb.blue)
        return luminance > 0.5
    }

    private static func linear(_ component: Double) -> Double {
        component <= 0.03928
            ? component / 12.92
            : pow((component + 0.055) / 1.055, 2.4)
    }
}

// MARK: - Hex colours

extension Color {
    init(hex: String) {
        let rgb = Color.components(fromHex: hex)
        self.init(.sRGB, red: rgb.red, green: rgb.green, blue: rgb.blue, opacity: 1)
    }

    static func components(fromHex hex: String) -> (red: Double, green: Double, blue: Double) {
        var value = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if value.hasPrefix("#") {
            value.removeFirst()
        }
        guard value.count == 6 else { return (1, 1, 1) }

        var raw: UInt64 = 0
        Scanner(string: value).scanHexInt64(&raw)

        return (
            red: Double((raw >> 16) & 0xFF) / 255,
            green: Double((raw >> 8) & 0xFF) / 255,
            blue: Double(raw & 0xFF) / 255
        )
    }
}
