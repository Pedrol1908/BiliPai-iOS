import Foundation

/// 上游 DetailRelatedVisibility.kt 的 Swift 对照：详情相关推荐区可见性。
enum DetailRelatedVisibility: Equatable {
    case waitingForPreference, empty, visible
    var isVisible: Bool { self == .visible }
}

enum DetailRelatedVisibilityPolicy {
    static func resolveDetailRelatedVisibility(showPreference: Bool?) -> DetailRelatedVisibility {
        guard let showPreference else { return .waitingForPreference }
        return showPreference ? .visible : .empty
    }
}