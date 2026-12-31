import Foundation

/// 上游 VideoActionCountText.kt 的 Swift 对照：本地显式操作触发的点赞/投币/收藏计数动画请求与门控。
final class VideoActionCountRequests {
    private(set) var like = 0
    private(set) var coin = 0
    private(set) var favorite = 0
    func requestLike() { like += 1 }
    func requestCoin() { coin += 1 }
    func requestFavorite() { favorite += 1 }
    func requestTriple() { requestLike(); requestCoin(); requestFavorite() }
}

enum VideoActionCountTextPolicy {
    static func shouldAnimateActivation(wasActive: Bool, isActive: Bool, request: Int, consumedRequest: Int, reducedMotion: Bool) -> Bool {
        !wasActive && isActive && !reducedMotion && request != 0 && request != consumedRequest
    }

    static func shouldAnimateCountChange(before: String, after: String, request: Int, consumedRequest: Int, reducedMotion: Bool) -> Bool {
        let hasDigit = before.contains(where: { $0.isNumber }) || after.contains(where: { $0.isNumber })
        return !reducedMotion && before != after && request != 0 && request != consumedRequest && hasDigit
    }
}