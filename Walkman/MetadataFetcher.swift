import Foundation
import AVFoundation
import UIKit
import CryptoKit

/// Online track metadata lookup + artwork download (iTunes Search API), with a
/// small disk cache so launches don't re-hit the network for known tracks.
actor MetadataFetcher {
    static let shared = MetadataFetcher()

    struct TrackMetadata: Sendable {
        var title: String
        var artist: String
        var album: String
        var artworkURL: URL?
    }

    private var memoryCache: [String: TrackMetadata] = [:]
    private var inFlight: [String: Task<TrackMetadata?, Never>] = [:]

    private let cacheDir: URL = {
        let dir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("mono-artwork", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }()

    // MARK: - Public API

    /// Enrich a local file with whatever we can learn: embedded tags win,
    /// anything missing is filled in from the iTunes catalog, then cached.
    func enrich(fileURL: URL, embeddedTitle: String?, embeddedArtist: String?, embeddedAlbum: String?) async -> (title: String, artist: String, album: String, artwork: UIImage?) {
        let filenameTitle = Self.cleanFilename(fileURL.lastPathComponent)
        let queryTitle = embeddedTitle ?? filenameTitle
        let queryArtist = embeddedArtist // may be nil

        // 1) Try online lookup (cached in memory + disk)
        let online = await lookup(title: queryTitle, artist: queryArtist)

        let finalTitle = embeddedTitle ?? online?.title ?? filenameTitle
        let finalArtist = embeddedArtist ?? online?.artist ?? "Unknown Artist"
        let finalAlbum = embeddedAlbum ?? online?.album ?? ""

        // 2) Artwork: embedded first, then downloaded art URL
        var art: UIImage? = nil
        if online?.artworkURL != nil {
            art = await artwork(for: online!.artworkURL!, cacheKey: cacheKey(queryTitle, queryArtist))
        }
        return (finalTitle, finalArtist, finalAlbum, art)
    }

    /// Fetch embedded title/artist/album/artwork straight from the file.
    func embeddedMetadata(for url: URL) async -> (title: String?, artist: String?, album: String?, artwork: UIImage?) {
        let asset = AVURLAsset(url: url)
        var title: String?, artist: String?, album: String?, art: UIImage?
        do {
            let items = try await asset.load(.commonMetadata)
            for item in items {
                if item.commonKey == .commonKeyTitle, let v = try? await item.load(.stringValue) { title = v }
                else if item.commonKey == .commonKeyArtist, let v = try? await item.load(.stringValue) { artist = v }
                else if item.commonKey == .commonKeyAlbumName, let v = try? await item.load(.stringValue) { album = v }
                else if item.commonKey == .commonKeyArtwork,
                        let data = try? await item.load(.dataValue),
                        let image = UIImage(data: data) {
                    art = image.preparingThumbnail(of: CGSize(width: 200, height: 200))
                }
            }
        } catch {
            print("[MetadataFetcher] embedded metadata read failed for \(url.lastPathComponent): \(error)")
        }
        return (title, artist, album, art)
    }

    // MARK: - Online lookup

    private func cacheKey(_ title: String, _ artist: String?) -> String {
        let base = "\(title.lowercased())|\((artist ?? "").lowercased())"
        return SHA256.hash(data: Data(base.utf8)).map { String(format: "%02x", $0) }.joined()
    }

    private func lookup(title: String, artist: String?) async -> TrackMetadata? {
        let key = cacheKey(title, artist)
        if let cached = memoryCache[key] { return cached }

        // De-duplicate concurrent identical lookups
        if let existing = inFlight[key] { return await existing.value }

        let task = Task { () -> TrackMetadata? in
            // Disk cache first
            if let disk = diskCachedMeta(for: key) { return disk }

            var query = title
            if let artist, !artist.isEmpty { query = "\(artist) \(title)" }
            guard let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
                  let url = URL(string: "https://itunes.apple.com/search?term=\(encoded)&entity=song&limit=1") else {
                return nil
            }
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                let resp = try JSONDecoder().decode(ITunesSearchResponse.self, from: data)
                guard let hit = resp.results.first else { return nil }
                let meta = TrackMetadata(
                    title: hit.trackName ?? title,
                    artist: hit.artistName ?? artist ?? "Unknown Artist",
                    album: hit.collectionName ?? "",
                    artworkURL: hit.artworkUrl100.flatMap { URL(string: $0.replacingOccurrences(of: "100x100bb", with: "600x600bb")) }
                )
                saveMetaToDisk(meta, for: key)
                return meta
            } catch {
                print("[MetadataFetcher] iTunes lookup failed for \"\(query)\": \(error)")
                return nil
            }
        }
        inFlight[key] = task
        let result = await task.value
        inFlight[key] = nil
        if let result { memoryCache[key] = result }
        return result
    }

    private func artwork(for url: URL, cacheKey key: String) async -> UIImage? {
        let fileURL = cacheDir.appendingPathComponent("\(key).img")
        if let data = try? Data(contentsOf: fileURL), let img = UIImage(data: data) {
            return img.preparingThumbnail(of: CGSize(width: 300, height: 300))
        }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            if let img = UIImage(data: data) {
                try? data.write(to: fileURL)
                return img.preparingThumbnail(of: CGSize(width: 300, height: 300))
            }
        } catch {
            print("[MetadataFetcher] artwork download failed: \(error)")
        }
        return nil
    }

    // MARK: - Disk cache for metadata

    private func diskCachedMeta(for key: String) -> TrackMetadata? {
        let file = cacheDir.appendingPathComponent("\(key).json")
        guard let data = try? Data(contentsOf: file),
              let meta = try? JSONDecoder().decode(CachedMeta.self, from: data) else { return nil }
        return TrackMetadata(title: meta.title, artist: meta.artist, album: meta.album, artworkURL: meta.artworkURL.flatMap(URL.init(string:)))
    }

    private func saveMetaToDisk(_ meta: TrackMetadata, for key: String) {
        let meta = CachedMeta(title: meta.title, artist: meta.artist, album: meta.album, artworkURL: meta.artworkURL?.absoluteString)
        if let data = try? JSONEncoder().encode(meta) {
            let file = cacheDir.appendingPathComponent("\(key).json")
            try? data.write(to: file)
        }
    }

    private static func cleanFilename(_ name: String) -> String {
        var s = (name as NSString).deletingPathExtension
        s = s.replacingOccurrences(of: "_", with: " ")
        s = s.replacingOccurrences(of: ".", with: " ")
        // strip leading track numbers like "01 - " or "01."
        s = s.replacingOccurrences(of: "^\\d{1,3}[.\\-_]\\s*", with: "", options: .regularExpression)
        // collapse whitespace
        s = s.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression).trimmingCharacters(in: .whitespaces)
        return s.isEmpty ? name : s
    }
}

private struct CachedMeta: Codable {
    let title: String
    let artist: String
    let album: String
    let artworkURL: String?
}

private struct ITunesSearchResponse: Decodable {
    let results: [ITunesTrack]
}

private struct ITunesTrack: Decodable {
    let trackName: String?
    let artistName: String?
    let collectionName: String?
    let artworkUrl100: String?
}
