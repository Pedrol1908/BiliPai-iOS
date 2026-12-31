import Foundation

/// 上游 TopicDetailVisualPolicy.kt 的 Swift 对照：话题详情参与按钮样式、排序控件宽度与骨架条件。
enum TopicParticipateChrome: Equatable {
    case materialExtendedFab, miuixCompactButton, liquidGlassDock
}

enum TopicDetailVisualPolicy {
    static let participateButtonWidthDp = 148
    static let sortItemWidthDp = 72
    static let tagCapsuleSizeDp = 54
    static let tagCapsuleIconSizeDp = 28

    static func resolveParticipateChrome(uiStyle: HomeUiStyle, liquidGlassEnabled: Bool) -> TopicParticipateChrome {
        if liquidGlassEnabled { return .liquidGlassDock }
        if uiStyle == .miuix { return .miuixCompactButton }
        return .materialExtendedFab
    }

    static func resolveSortControlWidthDp(optionCount: Int) -> Int {
        sortItemWidthDp * min(max(optionCount, 1), 4)
    }

    static func shouldShowInitialSkeleton(isLoading: Bool, hasDetails: Bool, itemCount: Int) -> Bool {
        isLoading && !hasDetails && itemCount == 0
    }
}
