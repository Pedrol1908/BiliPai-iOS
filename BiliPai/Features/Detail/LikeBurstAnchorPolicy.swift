import Foundation

/// 上游 video/ui/feedback/LikeBurstAnchor.kt 的 Swift 对照：按钮锚点槽位（代际号防竞态清除，延迟 3500ms）与各动作锚点登记表。
struct AnchorBounds: Equatable {
    let x: Float
    let y: Float
    let width: Float
    let height: Float
}

final class LikeBurstAnchorSlot {
    static let clearDelayMs: Int64 = 3_500
    private let lock = NSLock()
    private var boundsValue: AnchorBounds?
    private var generation: Int64 = 0

    var bounds: AnchorBounds? {
        lock.lock(); defer { lock.unlock() }
        return boundsValue
    }

    func report(_ newBounds: AnchorBounds) {
        lock.lock(); defer { lock.unlock() }
        generation += 1
        boundsValue = newBounds
    }

    func scheduleClearIfStale() {
        lock.lock()
        let genAtDetach = generation
        lock.unlock()
        let delaySeconds = Double(LikeBurstAnchorSlot.clearDelayMs) / 1000.0
        DispatchQueue.main.asyncAfter(deadline: .now() + delaySeconds) { [weak self] in
            guard let self else { return }
            self.lock.lock(); defer { self.lock.unlock() }
            if self.generation == genAtDetach { self.boundsValue = nil }
        }
    }

    func clearIfGenerationMatches(_ expected: Int64) {
        lock.lock(); defer { lock.unlock() }
        if generation == expected { boundsValue = nil }
    }

    func currentGeneration() -> Int64 {
        lock.lock(); defer { lock.unlock() }
        return generation
    }
}

enum LikeBurstAnchorRegistry {
    static let likeIcon = LikeBurstAnchorSlot()
}

enum FavoriteActionAnchorRegistry {
    static let favoriteIcon = LikeBurstAnchorSlot()
}

enum FollowActionAnchorRegistry {
    static let followButton = LikeBurstAnchorSlot()
}

enum DownloadActionAnchorRegistry {
    static let downloadIcon = LikeBurstAnchorSlot()
}