import Foundation

/// 上游 PlaybackPageOwnership.kt 的 Swift 对照：按对象身份保留引用计数与页面回收判定。
final class PlaybackPageOwnership {
    private var references: [ObjectIdentifier: Int] = [:]

    func retain(_ player: AnyObject) {
        references[ObjectIdentifier(player), default: 0] += 1
    }

    func release(_ player: AnyObject) {
        let key = ObjectIdentifier(player)
        guard let count = references[key] else { return }
        if count == 1 { references.removeValue(forKey: key) } else { references[key] = count - 1 }
    }

    func isRetained(_ player: AnyObject) -> Bool { references[ObjectIdentifier(player)] != nil }
}

enum PlaybackSessionReclaimPolicy {
    static func shouldReclaimVideoPlaybackSession(isVisible: Bool, isSessionActive: Bool, currentPlayer: AnyObject?, currentBvid: String?, currentCid: Int64, pagePlayer: AnyObject, pageBvid: String, pageCid: Int64, isLeavingByNavigation: Bool = false) -> Bool {
        guard isVisible else { return false }
        return isLeavingByNavigation || !isSessionActive || currentPlayer !== pagePlayer || currentBvid != pageBvid || currentCid != pageCid
    }
}