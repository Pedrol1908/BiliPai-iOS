import Foundation
import Combine

/// 听视频/音乐播放历史（适配上游 audio PlayHistorySheet）
struct ListenHistoryEntry: Codable, Identifiable {
    var id: String { "\(bvid ?? "")-\(playedAt.timeIntervalSince1970)" }
    let bvid: String?
    let title: String
    let artist: String
    let cover: String?
    let playedAt: Date
}

final class ListenHistoryStore: ObservableObject {
    static let shared = ListenHistoryStore()
    @Published private(set) var entries: [ListenHistoryEntry] = []
    private let key = "bilipai.listen.history.v1"
    private let maxCount = 50

    private init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([ListenHistoryEntry].self, from: data) {
            entries = saved
        }
    }

    func record(bvid: String?, title: String, artist: String, cover: String?) {
        guard let bvid, !bvid.isEmpty, !title.isEmpty else { return }
        entries.removeAll { $0.bvid == bvid }
        let entry = ListenHistoryEntry(bvid: bvid, title: title, artist: artist, cover: cover, playedAt: Date())
        entries.insert(entry, at: 0)
        if entries.count > maxCount { entries = Array(entries.prefix(maxCount)) }
        save()
    }

    func remove(_ entry: ListenHistoryEntry) {
        entries.removeAll { $0.id == entry.id }
        save()
    }

    func clear() {
        entries = []
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
