import Foundation
import Combine

/// 上次播放记录（适配上游 playback.startup_auto_play_enabled「重新打开后继续播放」）
struct LastPlaybackEntry: Codable, Identifiable {
    var id: String { "\(bvid)-\(cid)" }
    let bvid: String
    let cid: Int
    let aid: Int
    let title: String
    let time: TimeInterval
    let updatedAt: Date
}

final class LastPlaybackStore: ObservableObject {
    static let shared = LastPlaybackStore()

    @Published private(set) var entry: LastPlaybackEntry?
    private let key = "bilipai.lastPlayback.v1"

    private init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode(LastPlaybackEntry.self, from: data) {
            entry = saved
        }
    }

    func save(bvid: String, cid: Int, aid: Int, title: String, time: TimeInterval) {
        guard !bvid.isEmpty, time.isFinite, time > 5 else { return }
        let item = LastPlaybackEntry(bvid: bvid, cid: cid, aid: aid, title: title.isEmpty ? "继续播放" : title, time: time, updatedAt: Date())
        entry = item
        if let data = try? JSONEncoder().encode(item) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func clear() {
        entry = nil
        UserDefaults.standard.removeObject(forKey: key)
    }
}
