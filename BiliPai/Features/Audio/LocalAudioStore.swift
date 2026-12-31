import Foundation
import AVFoundation
import Combine

/// 本地音频库（对齐上游 LocalAudioLibraryPage / LocalAudioScanner / LocalAudioTagReader 的 iOS 等效实现）
@MainActor
final class LocalAudioStore: ObservableObject {
    static let shared = LocalAudioStore()
    @Published private(set) var tracks: [LocalAudioTrack] = []
    @Published private(set) var loading = false
    @Published var errorMessage: String?

    private let folderName = "LocalAudio"
    static let supportedExtensions: Set<String> = [
        "mp3", "flac", "m4a", "aac", "wav", "ogg", "opus", "alac", "aif", "aiff", "aifc", "caf", "m4b"
    ]

    private var directory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(folderName, isDirectory: true)
    }

    private init() {}

    func load() async {
        guard !loading else { return }
        loading = true
        errorMessage = nil
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let files = try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
                .filter { Self.supportedExtensions.contains($0.pathExtension.lowercased()) }
            var loaded: [LocalAudioTrack] = []
            for url in files {
                loaded.append(await Self.makeTrack(url: url))
            }
            tracks = loaded.sorted { $0.displayTitle.localizedCompare($1.displayTitle) == .orderedAscending }
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    func importFiles(_ urls: [URL]) async {
        errorMessage = nil
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            for url in urls {
                let accessing = url.startAccessingSecurityScopedResource()
                defer { if accessing { url.stopAccessingSecurityScopedResource() } }
                let ext = url.pathExtension.lowercased()
                guard Self.supportedExtensions.contains(ext) else { continue }
                var dest = directory.appendingPathComponent(url.lastPathComponent)
                if FileManager.default.fileExists(atPath: dest.path) {
                    let base = url.deletingPathExtension().lastPathComponent
                    let stamp = Int(Date().timeIntervalSince1970)
                    dest = directory.appendingPathComponent("\(base)-\(stamp).\(ext)")
                }
                try FileManager.default.copyItem(at: url, to: dest)
            }
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// 导入整个文件夹内支持的音频文件（递归扫描，跳过隐藏文件）
    func importFolder(_ folder: URL) async {
        errorMessage = nil
        let accessing = folder.startAccessingSecurityScopedResource()
        defer { if accessing { folder.stopAccessingSecurityScopedResource() } }
        guard let enumerator = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: [.isRegularFileKey], options: [.skipsHiddenFiles]) else {
            errorMessage = "无法读取所选文件夹"
            return
        }
        var urls: [URL] = []
        for case let fileURL as URL in enumerator {
            if Self.supportedExtensions.contains(fileURL.pathExtension.lowercased()) {
                urls.append(fileURL)
            }
        }
        guard !urls.isEmpty else {
            errorMessage = "所选文件夹内没有支持的音频文件"
            return
        }
        await importFiles(urls)
    }

    /// 导入 M3U/M3U8/PLS 歌单中指向本机文件的音频条目（忽略远程 URL）
    func importPlaylist(_ playlistURL: URL) async {
        errorMessage = nil
        let accessing = playlistURL.startAccessingSecurityScopedResource()
        defer { if accessing { playlistURL.stopAccessingSecurityScopedResource() } }
        guard let text = (try? String(contentsOf: playlistURL, encoding: .utf8)) ?? (try? String(contentsOf: playlistURL, encoding: .utf16)) else {
            errorMessage = "无法读取歌单文件"
            return
        }
        let baseDir = playlistURL.deletingLastPathComponent()
        var entries: [String] = []
        for rawLine in text.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !line.isEmpty else { continue }
            if line.hasPrefix("#") {
                if let range = line.range(of: "#EXT") { _ = range }
                continue
            }
            if line.lowercased().hasPrefix("file" ) && line.contains("=") {
                if let value = line.split(separator: "=", maxSplits: 1).last {
                    entries.append(String(value).trimmingCharacters(in: .whitespacesAndNewlines))
                }
                continue
            }
            entries.append(line)
        }
        var urls: [URL] = []
        for entry in entries {
            let lower = entry.lowercased()
            if lower.hasPrefix("http://") || lower.hasPrefix("https://") { continue }
            let candidate: URL
            if let parsed = URL(string: entry), parsed.isFileURL {
                candidate = parsed
            } else if entry.hasPrefix("/") {
                candidate = URL(fileURLWithPath: entry)
            } else {
                candidate = baseDir.appendingPathComponent(entry)
            }
            if FileManager.default.fileExists(atPath: candidate.path), Self.supportedExtensions.contains(candidate.pathExtension.lowercased()) {
                urls.append(candidate)
            }
        }
        guard !urls.isEmpty else {
            errorMessage = "歌单内没有找到本机可导入的音频文件"
            return
        }
        await importFiles(urls)
    }

    func remove(_ track: LocalAudioTrack) {
        try? FileManager.default.removeItem(at: track.url)
        tracks.removeAll { $0.id == track.id }
    }

    private static func makeTrack(url: URL) async -> LocalAudioTrack {
        let asset = AVURLAsset(url: url)
        let duration = (try? await asset.load(.duration))?.seconds ?? 0
        let metadata = (try? await asset.load(.commonMetadata)) ?? []
        var title = ""
        var artist = ""
        var album = ""
        var artwork: Data?
        for item in metadata {
            guard let key = item.commonKey else { continue }
            switch key {
            case .commonKeyTitle: title = item.stringValue ?? ""
            case .commonKeyArtist: artist = item.stringValue ?? ""
            case .commonKeyAlbumName: album = item.stringValue ?? ""
            case .commonKeyArtwork: artwork = item.dataValue
            default: break
            }
        }
        let lrcURL = url.deletingPathExtension().appendingPathExtension("lrc")
        let lyrics = (try? String(contentsOf: lrcURL, encoding: .utf8)) ?? (try? String(contentsOf: lrcURL, encoding: .utf16))
        return LocalAudioTrack(
            id: url.path,
            url: url,
            fileName: url.deletingPathExtension().lastPathComponent,
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            artist: artist.trimmingCharacters(in: .whitespacesAndNewlines),
            album: album.trimmingCharacters(in: .whitespacesAndNewlines),
            duration: duration.isFinite ? max(0, duration) : 0,
            artworkData: artwork,
            lyrics: lyrics
        )
    }
}
