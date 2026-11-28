//
//  ICYMetadataReader.swift
//  ilovemusic-ios
//

import Foundation

/// Reads in-band ICY metadata (`StreamTitle`) from a Shoutcast/Icecast style MP3 stream.
///
/// The reader opens a second, tiny connection to the same stream and only parses the
/// metadata blocks that the server interleaves with the audio. It never plays or
/// buffers audio itself. When a stream announces no `icy-metaint` the connection is
/// closed, because there is no in-band title to read.
final class ICYMetadataReader: NSObject, URLSessionDataDelegate, @unchecked Sendable {

    /// Called on the main queue whenever the stream reports a new title.
    var onTitle: ((String) -> Void)?

    private var session: URLSession?
    private var task: URLSessionDataTask?

    private var metaint = 0
    private var audioRemaining = 0
    private var metaRemaining = 0
    private var awaitingLength = false
    private var buffer = Data()
    private var metaBuffer = Data()

    // MARK: - Lifecycle

    func start(url: URL) {
        stop()

        var request = URLRequest(url: url)
        request.setValue("1", forHTTPHeaderField: "Icy-MetaData")
        request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        request.timeoutInterval = 20

        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 20
        configuration.requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData

        let session = URLSession(configuration: configuration, delegate: self, delegateQueue: nil)
        let task = session.dataTask(with: request)

        self.session = session
        self.task = task
        task.resume()
    }

    func stop() {
        task?.cancel()
        task = nil
        session?.invalidateAndCancel()
        session = nil

        metaint = 0
        audioRemaining = 0
        metaRemaining = 0
        awaitingLength = false
        buffer.removeAll(keepingCapacity: false)
        metaBuffer.removeAll(keepingCapacity: false)
    }

    // MARK: - URLSessionDataDelegate

    func urlSession(_ session: URLSession,
                    dataTask: URLSessionDataTask,
                    didReceive response: URLResponse,
                    completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
        if let http = response as? HTTPURLResponse,
           let raw = http.value(forHTTPHeaderField: "icy-metaint"),
           let value = Int(raw.trimmingCharacters(in: .whitespacesAndNewlines)),
           value > 0 {
            metaint = value
            audioRemaining = value
            completionHandler(.allow)
        } else {
            // No in-band metadata on this stream - drop the extra connection.
            stop()
            completionHandler(.cancel)
        }
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        guard metaint > 0 else { return }
        buffer.append(data)
        parse()
    }

    // MARK: - Parsing

    private func parse() {
        while true {
            if audioRemaining == 0 && !awaitingLength && metaRemaining == 0 {
                audioRemaining = metaint
            }

            if audioRemaining > 0 {
                let take = min(audioRemaining, buffer.count)
                if take == 0 { return }
                buffer.removeFirst(take)
                audioRemaining -= take
                if audioRemaining > 0 { return }
                awaitingLength = true
                continue
            }

            if awaitingLength {
                if buffer.isEmpty { return }
                let length = Int(buffer.removeFirst()) * 16
                awaitingLength = false
                if length == 0 {
                    audioRemaining = metaint
                    continue
                }
                metaBuffer.removeAll(keepingCapacity: true)
                metaRemaining = length
                continue
            }

            if metaRemaining > 0 {
                let take = min(metaRemaining, buffer.count)
                if take == 0 { return }
                metaBuffer.append(contentsOf: buffer.prefix(take))
                buffer.removeFirst(take)
                metaRemaining -= take
                if metaRemaining > 0 { return }
                handleMetadata(metaBuffer)
                metaBuffer.removeAll(keepingCapacity: true)
                audioRemaining = metaint
                continue
            }

            return
        }
    }

    private func handleMetadata(_ data: Data) {
        guard !data.isEmpty else { return }

        let text: String
        if let utf8 = String(data: data, encoding: .utf8), !utf8.contains("\u{FFFD}") {
            text = utf8
        } else {
            text = String(data: data, encoding: .isoLatin1) ?? ""
        }

        guard let start = text.range(of: "StreamTitle='") else { return }
        let remainder = text[start.upperBound...]
        guard let end = remainder.firstIndex(of: "'") else { return }

        let title = String(remainder[..<end])
            .replacingOccurrences(of: "\0", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard !title.isEmpty else { return }

        DispatchQueue.main.async { [weak self] in
            self?.onTitle?(title)
        }
    }
}
