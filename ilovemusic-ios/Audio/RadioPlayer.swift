//
//  RadioPlayer.swift
//  ilovemusic-ios
//

import AVFoundation
import MediaPlayer
import Observation
import UIKit

/// Plays the I Love Music streams and keeps the system informed about them.
///
/// State changes are published through Observation, so the whole UI is driven by
/// this single source of truth.
@Observable
final class RadioPlayer {

    // MARK: - Observable state

    private(set) var station: Station?
    private(set) var isPlaying = false
    private(set) var isBuffering = false
    private(set) var nowPlayingTitle: String?
    private(set) var liveTrack: LiveTrack?
    private(set) var coverImage: UIImage?
    private(set) var favorites: Set<String> = []
    private(set) var lastErrorMessage: String?

    /// Playback level of the player, not the system output volume.
    var volume: Double = 0.85 {
        didSet {
            player.volume = Float(volume)
            UserDefaults.standard.set(volume, forKey: Self.volumeKey)
        }
    }

    let stations: [Station] = StationCatalog.all

    // MARK: - Private state

    @ObservationIgnored private let player = AVPlayer()
    @ObservationIgnored private let metadataReader = ICYMetadataReader()
    @ObservationIgnored private let liveMetadata = LiveMetadataService()
    @ObservationIgnored private var coverTask: URLSessionDataTask?
    @ObservationIgnored private var coverCache: [String: UIImage] = [:]
    @ObservationIgnored private var itemStatusObservation: NSKeyValueObservation?
    @ObservationIgnored private var timeControlObservation: NSKeyValueObservation?
    @ObservationIgnored private var notificationTokens: [NSObjectProtocol] = []
    @ObservationIgnored private var isSessionConfigured = false
    @ObservationIgnored private var shouldResumeAfterInterruption = false
    @ObservationIgnored private var artworkCache: [String: UIImage] = [:]

    private static let favoritesKey = "ilovemusic.favorites"
    private static let volumeKey = "ilovemusic.volume"
    private static let lastStationKey = "ilovemusic.lastStation"

    // MARK: - Init

    init() {
        favorites = Set(UserDefaults.standard.stringArray(forKey: Self.favoritesKey) ?? [])

        let savedVolume = UserDefaults.standard.object(forKey: Self.volumeKey) as? Double
        volume = savedVolume ?? 0.85

        player.volume = Float(volume)
        player.allowsExternalPlayback = true
        player.automaticallyWaitsToMinimizeStalling = true

        configureRemoteCommands()
        registerAudioSessionObservers()
        restoreLastStation()

        liveMetadata.onUpdate = { [weak self] in
            self?.applyLiveMetadata()
        }
    }

    // MARK: - Derived values

    /// The track ilovemusic.de reports for this channel, or the ICY title, or the channel name.
    var currentTrackTitle: String {
        if let liveTrack, !liveTrack.title.isEmpty {
            return liveTrack.title
        }
        guard let nowPlayingTitle else { return station?.name ?? "I Love Music" }
        if let range = nowPlayingTitle.range(of: " - ") {
            return String(nowPlayingTitle[range.upperBound...])
        }
        return nowPlayingTitle
    }

    /// The artist of the live track, the ICY artist, or the channel tagline.
    var currentTrackArtist: String {
        if let liveTrack, !liveTrack.artist.isEmpty {
            return liveTrack.artist
        }
        guard let station else { return "I Love Music" }
        guard let nowPlayingTitle else { return station.tagline }
        if let range = nowPlayingTitle.range(of: " - ") {
            let artist = String(nowPlayingTitle[..<range.lowerBound])
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if !artist.isEmpty { return artist }
        }
        return station.name
    }

    var favoriteStations: [Station] {
        stations.filter { favorites.contains($0.id) }
    }

    func isFavorite(_ station: Station) -> Bool {
        favorites.contains(station.id)
    }

    // MARK: - Playback control

    func play(_ station: Station) {
        if self.station?.id == station.id {
            if player.currentItem == nil {
                load(station)
            }
            startPlayback()
            return
        }

        self.station = station
        nowPlayingTitle = nil
        lastErrorMessage = nil
        UserDefaults.standard.set(station.id, forKey: Self.lastStationKey)

        load(station)
        startPlayback()
    }

    func togglePlayPause() {
        if isPlaying {
            pause()
        } else {
            resume()
        }
    }

    func pause() {
        player.pause()
        isPlaying = false
        isBuffering = false
        liveMetadata.stop()
        updateNowPlayingInfo()
    }

    func resume() {
        guard let station else { return }
        if player.currentItem == nil {
            load(station)
        }
        startPlayback()
    }

    func stop() {
        player.pause()
        metadataReader.stop()
        liveMetadata.stop()
        player.replaceCurrentItem(with: nil)
        station = nil
        nowPlayingTitle = nil
        liveTrack = nil
        coverImage = nil
        isPlaying = false
        isBuffering = false
        isSessionConfigured = false

        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
        MPNowPlayingInfoCenter.default().playbackState = .stopped
        try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
    }

    func nextStation() {
        guard let index = currentIndex else {
            play(stations[0])
            return
        }
        play(stations[(index + 1) % stations.count])
    }

    func previousStation() {
        guard let index = currentIndex else {
            play(stations[0])
            return
        }
        play(stations[(index - 1 + stations.count) % stations.count])
    }

    func toggleFavorite(_ station: Station) {
        if favorites.contains(station.id) {
            favorites.remove(station.id)
        } else {
            favorites.insert(station.id)
        }
        UserDefaults.standard.set(Array(favorites), forKey: Self.favoritesKey)
    }

    // MARK: - Internals

    private var currentIndex: Int? {
        guard let station else { return nil }
        return stations.firstIndex { $0.id == station.id }
    }

    private func load(_ station: Station) {
        let item = AVPlayerItem(url: station.streamURL)
        item.preferredForwardBufferDuration = 4
        observe(item)
        player.replaceCurrentItem(with: item)
        startMetadataReader(for: station)
    }

    private func startPlayback() {
        activateAudioSession()
        player.play()
        isPlaying = true
        isBuffering = true
        liveMetadata.start()
        applyLiveMetadata()
        updateNowPlayingInfo()
    }

    private func activateAudioSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            if !isSessionConfigured {
                try session.setCategory(.playback, mode: .default, options: [])
                isSessionConfigured = true
            }
            try session.setActive(true, options: [])
        } catch {
            lastErrorMessage = "Die Audioausgabe konnte nicht gestartet werden."
        }
    }

    private func restoreLastStation() {
        guard let savedID = UserDefaults.standard.string(forKey: Self.lastStationKey),
              let saved = stations.first(where: { $0.id == savedID }) else { return }
        station = saved
    }

    private func startMetadataReader(for station: Station) {
        metadataReader.stop()
        metadataReader.onTitle = { [weak self] title in
            guard let self else { return }
            self.nowPlayingTitle = title
            self.updateNowPlayingInfo()
        }
        metadataReader.start(url: station.streamURL)
    }

    private func applyLiveMetadata() {
        guard let station, let channelID = station.channelID else { return }
        guard let track = liveMetadata.track(for: channelID) else { return }

        let changed = track != liveTrack
        liveTrack = track

        if changed {
            loadCover(for: track)
        }
        updateNowPlayingInfo()
    }

    private func loadCover(for track: LiveTrack) {
        coverTask?.cancel()

        guard let url = track.coverURL else {
            coverImage = nil
            return
        }

        if let cached = coverCache[url.absoluteString] {
            coverImage = cached
            return
        }

        let task = URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let data, let image = UIImage(data: data) else { return }
            DispatchQueue.main.async {
                guard let self else { return }
                if self.coverCache.count > 40 {
                    self.coverCache.removeAll()
                }
                self.coverCache[url.absoluteString] = image
                self.coverImage = image
                self.updateNowPlayingInfo()
            }
        }
        coverTask = task
        task.resume()
    }

    // MARK: - Key-value observation

    private func observe(_ item: AVPlayerItem) {
        itemStatusObservation = item.observe(\.status, options: [.new, .initial]) { [weak self] item, _ in
            let status = item.status
            let message = item.error?.localizedDescription
            DispatchQueue.main.async {
                self?.handleItemStatus(status, errorMessage: message)
            }
        }

        if timeControlObservation == nil {
            timeControlObservation = player.observe(\.timeControlStatus, options: [.new]) { [weak self] player, _ in
                let status = player.timeControlStatus
                DispatchQueue.main.async {
                    self?.handleTimeControlStatus(status)
                }
            }
        }
    }

    private func handleItemStatus(_ status: AVPlayerItem.Status, errorMessage: String?) {
        switch status {
        case .readyToPlay:
            isBuffering = false
            lastErrorMessage = nil
        case .failed:
            isBuffering = false
            isPlaying = false
            lastErrorMessage = errorMessage ?? "Der Stream konnte nicht geladen werden."
        case .unknown:
            isBuffering = true
        @unknown default:
            break
        }
    }

    private func handleTimeControlStatus(_ status: AVPlayer.TimeControlStatus) {
        switch status {
        case .playing:
            isPlaying = true
            isBuffering = false
        case .waitingToPlayAtSpecifiedRate:
            isBuffering = true
        case .paused:
            isBuffering = false
        @unknown default:
            break
        }
    }

    // MARK: - Now Playing

    private func artwork(for station: Station) -> UIImage {
        if let cached = artworkCache[station.id] {
            return cached
        }
        let image = NowPlayingArtwork.image(for: station)
        artworkCache[station.id] = image
        return image
    }

    private func updateNowPlayingInfo() {
        guard let station else {
            MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
            MPNowPlayingInfoCenter.default().playbackState = .stopped
            return
        }

        let image = coverImage ?? artwork(for: station)
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: currentTrackTitle,
            MPMediaItemPropertyArtist: currentTrackArtist,
            MPMediaItemPropertyAlbumTitle: station.name,
            MPMediaItemPropertyArtwork: MPMediaItemArtwork(boundsSize: image.size) { _ in image },
            MPNowPlayingInfoPropertyIsLiveStream: true,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0,
            MPNowPlayingInfoPropertyExternalContentIdentifier: station.id,
            MPNowPlayingInfoPropertyMediaType: MPNowPlayingInfoMediaType.audio.rawValue
        ]

        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
        MPNowPlayingInfoCenter.default().playbackState = isPlaying ? .playing : .paused
    }

    // MARK: - Remote commands

    private func configureRemoteCommands() {
        let center = MPRemoteCommandCenter.shared()

        center.playCommand.isEnabled = true
        center.playCommand.addTarget { [weak self] _ in
            self?.resume()
            return .success
        }

        center.pauseCommand.isEnabled = true
        center.pauseCommand.addTarget { [weak self] _ in
            self?.pause()
            return .success
        }

        center.togglePlayPauseCommand.isEnabled = true
        center.togglePlayPauseCommand.addTarget { [weak self] _ in
            self?.togglePlayPause()
            return .success
        }

        center.nextTrackCommand.isEnabled = true
        center.nextTrackCommand.addTarget { [weak self] _ in
            self?.nextStation()
            return .success
        }

        center.previousTrackCommand.isEnabled = true
        center.previousTrackCommand.addTarget { [weak self] _ in
            self?.previousStation()
            return .success
        }

        center.changePlaybackPositionCommand.isEnabled = false
        center.seekForwardCommand.isEnabled = false
        center.seekBackwardCommand.isEnabled = false
        center.skipForwardCommand.isEnabled = false
        center.skipBackwardCommand.isEnabled = false
    }

    // MARK: - Audio session notifications

    private func registerAudioSessionObservers() {
        let center = NotificationCenter.default
        let session = AVAudioSession.sharedInstance()

        notificationTokens.append(
            center.addObserver(forName: AVAudioSession.interruptionNotification,
                               object: session,
                               queue: .main) { [weak self] notification in
                self?.handleInterruption(notification)
            }
        )

        notificationTokens.append(
            center.addObserver(forName: AVAudioSession.routeChangeNotification,
                               object: session,
                               queue: .main) { [weak self] notification in
                self?.handleRouteChange(notification)
            }
        )
    }

    private func handleInterruption(_ notification: Notification) {
        guard let rawType = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: rawType) else { return }

        switch type {
        case .began:
            shouldResumeAfterInterruption = isPlaying
            player.pause()
            isPlaying = false
            isBuffering = false
        case .ended:
            let rawOptions = notification.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
            let options = AVAudioSession.InterruptionOptions(rawValue: rawOptions)
            if shouldResumeAfterInterruption, options.contains(.shouldResume) {
                resume()
            }
        @unknown default:
            break
        }

        shouldResumeAfterInterruption = false
        updateNowPlayingInfo()
    }

    private func handleRouteChange(_ notification: Notification) {
        guard let rawReason = notification.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt,
              let reason = AVAudioSession.RouteChangeReason(rawValue: rawReason) else { return }

        if reason == .oldDeviceUnavailable, isPlaying {
            pause()
        }
    }
}
