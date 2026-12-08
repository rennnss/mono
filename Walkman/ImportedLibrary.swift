import Foundation
import UIKit

/// Persistent store for user-imported audio files.
///
/// Files are COPIED into the app's Application Support container so the
/// library survives relaunches, then described by a small JSON manifest.
/// Artwork is cached as downscaled JPEGs next to the manifest so launches
/// don't re-read or re-fetch anything.
enum ImportedLibrary {
    private static let manifestName = "library.json"
    private static let importsFolder = "Imports"
    private static let artworkFolder = "Artwork"

    struct Entry: Codable {
        let id: UUID
        let fileName: String
        let sourceName: String
        var title: String
        var artist: String
        var album: String
        var hasArtwork: Bool
    }

    private static var importsURL: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        return base.appendingPathComponent(importsFolder, isDirectory: true)
    }

    private static var artworkURL: URL {
        importsURL.appendingPathComponent(artworkFolder, isDirectory: true)
    }

    private static var manifestURL: URL {
        importsURL.appendingPathComponent(manifestName)
    }

    private static func artworkPath(for id: UUID) -> URL {
        artworkURL.appendingPathComponent(id.uuidString).appendingPathExtension("jpg")
    }

    private static func prepareDirectories() throws {
        try FileManager.default.createDirectory(at: artworkURL, withIntermediateDirectories: true)
    }

    // MARK: - Load

    /// All imported items, reconstructed from disk. Fast: no scanning, no network.
    static func load() -> [MusicItem] {
        guard let data = try? Data(contentsOf: manifestURL),
              let entries = try? JSONDecoder().decode([Entry].self, from: data) else {
            return []
        }
        return entries.compactMap { entry in
            let url = importsURL.appendingPathComponent(entry.fileName)
            guard FileManager.default.fileExists(atPath: url.path) else { return nil }
            let art = entry.hasArtwork
                ? UIImage(contentsOfFile: artworkPath(for: entry.id).path)
                : nil
            return MusicItem(id: entry.id, url: url, title: entry.title,
                             artist: entry.artist, album: entry.album, artwork: art)
        }
    }

    // MARK: - Copy in

    struct StagedItem {
        let item: MusicItem
        let isNew: Bool
    }

    /// Copy files into the library (synchronously, call off the main thread).
    /// Returns one staged item per input URL; duplicates of the same source file are skipped.
    static func stageImport(_ urls: [URL]) throws -> [StagedItem] {
        try prepareDirectories()
        var entries = loadEntries() ?? []
        var staged: [StagedItem] = []

        for source in urls {
            let scoped = source.startAccessingSecurityScopedResource()
            defer { if scoped { source.stopAccessingSecurityScopedResource() } }

            let sourceName = source.lastPathComponent
            if let existing = entries.first(where: { $0.sourceName == sourceName }) {
                // Already imported under the same source name — reuse it.
                let url = importsURL.appendingPathComponent(existing.fileName)
                let art = existing.hasArtwork ? UIImage(contentsOfFile: artworkPath(for: existing.id).path) : nil
                staged.append(StagedItem(item: MusicItem(id: existing.id, url: url, title: existing.title,
                                                         artist: existing.artist, album: existing.album,
                                                         artwork: art),
                                         isNew: false))
                continue
            }

            let id = UUID()
            let ext = source.pathExtension.isEmpty ? "audio" : source.pathExtension
            let fileName = "\(id.uuidString).\(ext)"
            let dest = importsURL.appendingPathComponent(fileName)
            try FileManager.default.copyItem(at: source, to: dest)

            let stubTitle = (source.lastPathComponent as NSString).deletingPathExtension
            let entry = Entry(id: id, fileName: fileName, sourceName: sourceName,
                              title: stubTitle, artist: "Unknown Artist", album: "", hasArtwork: false)
            entries.append(entry)
            staged.append(StagedItem(item: MusicItem(id: id, url: dest, title: stubTitle,
                                                      artist: "Unknown Artist", album: "", artwork: nil),
                                      isNew: true))
        }

        try saveEntries(entries)
        return staged
    }

    /// Persist metadata + (optional) artwork for a staged item after enrichment.
    static func finalize(id: UUID, title: String, artist: String, album: String, artwork: UIImage?) {
        guard var entries = loadEntries(), let index = entries.firstIndex(where: { $0.id == id }) else { return }
        entries[index].title = title
        entries[index].artist = artist
        entries[index].album = album
        if let artwork {
            if let jpeg = artwork.jpegData(compressionQuality: 0.82) {
                try? jpeg.write(to: artworkPath(for: id), options: .atomic)
                entries[index].hasArtwork = true
            }
        }
        try? saveEntries(entries)
    }

    /// Remove an imported item and its files.
    static func remove(id: UUID) {
        guard var entries = loadEntries(), let index = entries.firstIndex(where: { $0.id == id }) else { return }
        let entry = entries.remove(at: index)
        try? FileManager.default.removeItem(at: importsURL.appendingPathComponent(entry.fileName))
        try? FileManager.default.removeItem(at: artworkPath(for: id))
        try? saveEntries(entries)
    }

    // MARK: - Private

    private static func loadEntries() -> [Entry]? {
        guard let data = try? Data(contentsOf: manifestURL) else { return [] }
        return try? JSONDecoder().decode([Entry].self, from: data)
    }

    private static func saveEntries(_ entries: [Entry]) throws {
        try prepareDirectories()
        let data = try JSONEncoder().encode(entries)
        try data.write(to: manifestURL, options: .atomic)
    }
}
