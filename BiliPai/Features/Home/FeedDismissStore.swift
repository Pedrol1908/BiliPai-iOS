import Foundation
import Combine

/// 首页「不感兴趣」本地隐藏（对齐上游推荐反馈的 iOS 本地等效实现，持久化隐藏的 bvid）
final class FeedDismissStore: ObservableObject {
    static let shared = FeedDismissStore()
    @Published private(set) var hiddenBVids: Set<String> = []
    private let key = "bilipai.dismissed.videos"

    private init() {
        hiddenBVids = Set(UserDefaults.standard.stringArray(forKey: key) ?? [])
        _ = NotificationCenter.default.addObserver(forName: .settingsBackupRestored, object: nil, queue: .main) { [weak self] _ in
            self?.reload()
        }
    }

    func hide(_ bvid: String) {
        guard !bvid.isEmpty else { return }
        hiddenBVids.insert(bvid)
        save()
    }

    func isHidden(_ bvid: String?) -> Bool {
        guard let bvid else { return false }
        return hiddenBVids.contains(bvid)
    }

    func clear() {
        hiddenBVids = []
        save()
    }

    func reload() {
        hiddenBVids = Set(UserDefaults.standard.stringArray(forKey: key) ?? [])
    }

    private func save() {
        UserDefaults.standard.set(Array(hiddenBVids), forKey: key)
    }
}
