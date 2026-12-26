import Foundation

/// 播放进度记忆（适配上游「播放记忆」）：按 bvid-cid 记录上次播放位置，下次进入自动续播
final class PlaybackProgressStore {
    static let shared = PlaybackProgressStore()
    private let key = "bilipai.progress.v1"
    private var map: [String: Double] = [:]

    private init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([String: Double].self, from: data) {
            map = saved
        }
    }

    static func key(bvid: String, cid: Int) -> String { "\(bvid)-\(cid)" }

    func progress(for key: String) -> TimeInterval {
        TimeInterval(map[key] ?? 0)
    }

    func save(_ time: TimeInterval, for key: String) {
        guard time.isFinite, time > 3 else { return }
        map[key] = time
        persist()
    }

    func clear(_ key: String) {
        map.removeValue(forKey: key)
        persist()
    }

    func clearAll() {
        map.removeAll()
        persist()
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(map) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}