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
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 14) {
                            ZStack {
                                LinearGradient(colors: StationPalette.magenta.colors,
                                               startPoint: .topLeading,
                                               endPoint: .bottomTrailing)
                                Image(systemName: "heart.fill")
                                    .font(.system(size: 26, weight: .bold))
                                    .foregroundStyle(.white)
                            }
                            .frame(width: 58, height: 58)
                            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))

                            VStack(alignment: .leading, spacing: 2) {
                                Text("I Love Music")
                                    .font(.headline)
                                Text("Radio für iPhone")
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        Text("Alle Sender von ilovemusic.de – live, ohne Anmeldung und ohne Werbeunterbrechung durch die App.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }

                Section("Sender") {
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
                    Text("Diese App ist ein inoffizieller Player für die Streams von I Love Music. Alle Streams, Namen und Marken gehören der I Love Music Radio GmbH.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("App") {
                    LabeledContent("Version", value: version)
                    LabeledContent("Build", value: build)
                }
            }
            .navigationTitle("Info")
        }
    }
}

#Preview {
    AboutView()
        .environment(RadioPlayer())
}
