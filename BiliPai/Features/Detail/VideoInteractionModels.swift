import Foundation

/// 上游 video/usecase/VideoInteractionUseCase.kt 的 Swift 对照：互动状态模型、三连结果摘要与切换规则。
struct VideoInteractionStatus: Equatable {
    var isLiked: Bool = false
    var isFavorited: Bool = false
    var isFollowing: Bool = false
    var coinCount: Int = 0
}

struct TripleActionResult: Equatable {
    let likeSuccess: Bool
    let coinSuccess: Bool
    let coinMessage: String?
    let favoriteSuccess: Bool

    var allSuccess: Bool {
        likeSuccess && coinSuccess && favoriteSuccess
    }

    func toSummaryMessage() -> String {
        if allSuccess { return "Triple action success!" }
        var parts: [String] = []
        if likeSuccess { parts.append("Like OK") }
        if coinSuccess {
            parts.append("Coin OK")
        } else if let coinMessage = coinMessage {
            parts.append("Coin: \(coinMessage)")
        }
        if favoriteSuccess { parts.append("Favorite OK") }
        return parts.joined(separator: " ")
    }
}

enum VideoInteractionTogglePolicy {
    static func nextLiked(currentlyLiked: Bool) -> Bool { !currentlyLiked }
    static func nextDisliked(currentlyDisliked: Bool) -> Bool { !currentlyDisliked }
    static func nextFavorited(currentlyFavorited: Bool) -> Bool { !currentlyFavorited }
    static func nextFollowing(currentlyFollowing: Bool) -> Bool { !currentlyFollowing }
    static func nextInWatchLater(currentlyInWatchLater: Bool) -> Bool { !currentlyInWatchLater }
}