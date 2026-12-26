import Foundation
import SwiftUI

@MainActor
final class DownloadManager: ObservableObject {
    static var shared: DownloadManager?
    @Published private(set) var records: [DownloadRecord] = []
    private let storageKey = "bilipai.downloads.v1"
    private let api: BiliAPI

    init(api: BiliAPI) {
        self.api = api
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let saved = try? JSONDecoder().decode([DownloadRecord].self, from: data) {
            records = saved
        }
    }

    private var directory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("BiliPaiOffline", isDirectory: true)
    }

    func localPlaybackURL(for record: DownloadRecord) -> URL? {
        let url = directory.appendingPathComponent(record.videoPath)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    @discardableResult
    func enqueue(bvid: String, cid: Int, aid: Int, title: String, quality: Int) async -> String? {
        guard let source = try? await api.playback(bvid: bvid, cid: cid, quality: quality),
              let (videoURL, audioURL) = PlayerModel.pickStreams(from: source) else { return nil }
        let id = "\(bvid)-\(cid)"
        let videoName = "\(id)-video.mp4"
        let audioName = "\(id)-audio.m4a"
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            var record = DownloadRecord(
                id: id, bvid: bvid, cid: cid, aid: aid, title: title, quality: quality,
                videoPath: videoName, audioPath: audioURL != nil ? audioName : nil,
                completed: false, progress: 0.05, createdAt: Date()
            )
            records.insert(record, at: 0)
            save()
            try await download(videoURL, to: directory.appendingPathComponent(videoName))
            record.progress = audioURL != nil ? 0.6 : 0.95
            save()
            if let audioURL {
                try await download(audioURL, to: directory.appendingPathComponent(audioName))
            }
            record.progress = 1
            record.completed = true
            update(record)
            return id
        } catch {
            return nil
        }
    }

    func delete(_ record: DownloadRecord) {
        let v = directory.appendingPathComponent(record.videoPath)
        try? FileManager.default.removeItem(at: v)
        if let audio = record.audioPath {
            try? FileManager.default.removeItem(at: directory.appendingPathComponent(audio))
        }
        records.removeAll { $0.id == record.id }
        save()
    }

    private func download(_ urlString: String, to destination: URL) async throws {
        guard let url = URL(string: urlString) else { throw BiliError.transport("无效下载地址") }
        var req = URLRequest(url: url)
        req.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X)", forHTTPHeaderField: "User-Agent")
        req.setValue("https://www.bilibili.com/", forHTTPHeaderField: "Referer")
        let cookie = api.transport.vault.cookieHeader
        if !cookie.isEmpty { req.setValue(cookie, forHTTPHeaderField: "Cookie") }
        let (temp, response) = try await URLSession.shared.download(for: req)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw BiliError.transport("下载失败")
        }
        try? FileManager.default.removeItem(at: destination)
        try FileManager.default.moveItem(at: temp, to: destination)
    }

    private func update(_ record: DownloadRecord) {
        guard let idx = records.firstIndex(where: { $0.id == record.id }) else { return }
        records[idx] = record
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
}