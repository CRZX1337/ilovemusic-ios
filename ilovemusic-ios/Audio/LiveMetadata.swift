//
//  LiveMetadata.swift
//  ilovemusic-ios
//

import Foundation

/// The track a channel is playing right now, as published by ilovemusic.de.
struct LiveTrack: Equatable {
    let artist: String
    let title: String
    let coverURL: URL?
}

/// Polls the broadcaster's playlist endpoint, which returns the current track of
/// every channel in one response.
///
/// `https://ilovemusic.de/typo3conf/ext/ep_channel/Scripts/playlist.php` answers with a
/// JSON object keyed `channel-<id>`, holding `channel_id`, `artist`, `title` and `cover`.
/// The site itself refreshes it every 35 seconds.
final class LiveMetadataService {

    /// Called on the main queue whenever new data arrived.
    var onUpdate: (() -> Void)?

    private(set) var tracks: [String: LiveTrack] = [:]

    private var timer: Timer?
    private var inFlight = false

    private static let endpoint = URL(string: "https://ilovemusic.de/typo3conf/ext/ep_channel/Scripts/playlist.php")!
    private static let pollingInterval: TimeInterval = 25

    func track(for channelID: String) -> LiveTrack? {
        tracks[channelID]
    }

    func start() {
        guard timer == nil else { return }
        fetch()

        let timer = Timer(timeInterval: Self.pollingInterval, repeats: true) { [weak self] _ in
            self?.fetch()
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    // MARK: - Network

    private func fetch() {
        guard !inFlight else { return }
        inFlight = true

        var request = URLRequest(url: Self.endpoint)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.timeoutInterval = 15

        URLSession.shared.dataTask(with: request) { [weak self] data, _, _ in
            let parsed = data.flatMap(Self.parse)
            DispatchQueue.main.async {
                guard let self else { return }
                self.inFlight = false
                if let parsed {
                    self.tracks = parsed
                    self.onUpdate?()
                }
            }
        }.resume()
    }

    private static func parse(_ data: Data) -> [String: LiveTrack]? {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }

        var result: [String: LiveTrack] = [:]

        for value in root.values {
            guard let entry = value as? [String: Any],
                  let artist = entry["artist"] as? String,
                  let title = entry["title"] as? String else { continue }

            let channelID: String
            if let raw = entry["channel_id"] as? String {
                channelID = raw
            } else if let raw = entry["channel_id"] as? Int {
                channelID = String(raw)
            } else {
                continue
            }

            let coverPath = entry["cover"] as? String ?? ""
            let coverURL = coverPath.isEmpty
                ? nil
                : URL(string: "https://ilovemusic.de\(coverPath)")

            result[channelID] = LiveTrack(artist: artist.trimmingCharacters(in: .whitespacesAndNewlines),
                                          title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                                          coverURL: coverURL)
        }

        return result
    }
}
