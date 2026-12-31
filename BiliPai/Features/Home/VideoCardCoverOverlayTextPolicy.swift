import Foundation

/// 上游 VideoCardCoverOverlayTextPolicy.kt 的 Swift 对照：封面叠字轻阴影参数。
struct VideoCardCoverTextShadow: Equatable {
    let alpha: Float
    let offsetX: Float
    let offsetY: Float
    let blurRadius: Float
}

enum VideoCardCoverOverlayTextPolicy {
    static func resolveVideoCardCoverOverlayTextShadow() -> VideoCardCoverTextShadow {
        VideoCardCoverTextShadow(alpha: 0.55, offsetX: 0, offsetY: 1, blurRadius: 3.2)
    }
}