//
//  AboutView.swift
//  ilovemusic-ios
//

import SwiftUI

struct AboutView: View {
    @Environment(RadioPlayer.self) private var player

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    }

    private var build: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 14) {
                        BrandWordmark(height: 26)

                        Text("Das Beste aus allen I Love Music Channels – live, ohne Anmeldung und ohne Umwege.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 6)
                }

                Section("Channels") {
                    LabeledContent("Verfügbar", value: "\(player.stations.count)")
                    LabeledContent("Favoriten", value: "\(player.favoriteStations.count)")
                }

                Section("Streaming") {
                    LabeledContent("Format", value: "MP3 · 192 kbit/s")
                    LabeledContent("Übertragung", value: "HTTPS")
                    Link(destination: URL(string: "https://ilovemusic.de")!) {
                        LabeledContent("ilovemusic.de", value: "Öffnen")
                    }
                }

                Section {
                    Text("Diese App ist ein inoffizieller Player. Alle Channels, Streams, Namen und Marken gehören der I Love Music Radio GmbH.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("App") {
                    LabeledContent("Version", value: version)
                    LabeledContent("Build", value: build)
                }
            }
            .navigationTitle("Info")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    AboutView()
        .environment(RadioPlayer())
}
