import Foundation

/// 上游 VideoCardCoverStatsLayoutPolicy.kt 的 Swift 对照：封面统计角标宽度估算、在线数显示门控与底部留白。
struct VideoCardCompactCoverStatsLayout: Equatable {
    let primaryMinWidthDp: Float
    let secondaryMinWidthDp: Float
    let showSecondaryStat: Bool
    let showOnlineCount: Bool
    let statsEndPaddingDp: Float
}

struct VideoCardCoverOverlayBottomLayout: Equatable {
    let historyProgressBarHeightDp: Float
    let compactStatsBottomPaddingDp: Float
    let floatingDurationBottomPaddingDp: Float
}

enum VideoCardCoverStatsLayoutPolicy {
    private static let compactStatBadgeSpacingDp: Float = 6
    private static let compactDurationBadgeSpacingDp: Float = 6
    private static let compactOnlineBadgeMinWidthDp: Float = 52
    private static let historyProgressBarHeightDp: Float = 2
    private static let historyProgressBarClearanceDp: Float = 2
    private static let compactStatsBaseBottomPaddingDp: Float = 0
    private static let floatingDurationBaseBottomPaddingDp: Float = 4

    static func resolveVideoCardPrimaryStatBadgeMinWidthDp(statText: String) -> Float {
        let normalizedLength = max(statText.trimmingCharacters(in: .whitespacesAndNewlines).count, 3)
        return min(max(34 + Float(normalizedLength) * 6, 52), 72)
    }

    static func resolveVideoCardSecondaryStatBadgeMinWidthDp(statText: String) -> Float {
        let normalizedLength = max(statText.trimmingCharacters(in: .whitespacesAndNewlines).count, 3)
        return min(max(40 + Float(normalizedLength) * 6, 58), 76)
    }

    static func resolveVideoCardDurationStatMinWidthDp(durationText: String) -> Float {
        let normalizedLength = max(durationText.trimmingCharacters(in: .whitespacesAndNewlines).count, 4)
        return min(max(30 + Float(normalizedLength) * 6, 44), 68)
    }

    static func resolveVideoCardCompactCoverStatsLayout(availableWidthDp: Float, primaryStatText: String, secondaryStatText: String?, hasOnlineCount: Bool, durationBadgeMinWidthDp: Float = 0, durationStatMinWidthDp: Float = 0) -> VideoCardCompactCoverStatsLayout {
        let primaryMinWidth = resolveVideoCardPrimaryStatBadgeMinWidthDp(statText: primaryStatText)
        let showSecondary = secondaryStatText != nil && !secondaryStatText!.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let secondaryMinWidth = showSecondary ? resolveVideoCardSecondaryStatBadgeMinWidthDp(statText: secondaryStatText ?? "") : 0
        let durationReserveWidth = durationBadgeMinWidthDp > 0 ? durationBadgeMinWidthDp + compactDurationBadgeSpacingDp : 0
        let hasDurationStat = durationStatMinWidthDp > 0
        let durationStatRequired = hasDurationStat ? durationStatMinWidthDp + compactStatBadgeSpacingDp : 0
        let statsAvailableWidth = max(availableWidthDp - durationReserveWidth, 0)
        let requiredForPrimaryAndDuration = primaryMinWidth + durationStatRequired
        let requiredForPrimaryAndSecondary = requiredForPrimaryAndDuration + (showSecondary ? compactStatBadgeSpacingDp + secondaryMinWidth : 0)
        let requiredWithOnline = requiredForPrimaryAndSecondary + (hasOnlineCount ? compactStatBadgeSpacingDp + compactOnlineBadgeMinWidthDp : 0)
        return VideoCardCompactCoverStatsLayout(primaryMinWidthDp: primaryMinWidth, secondaryMinWidthDp: secondaryMinWidth, showSecondaryStat: showSecondary, showOnlineCount: hasOnlineCount && statsAvailableWidth >= requiredWithOnline, statsEndPaddingDp: durationReserveWidth)
    }

    static func resolveVideoCardCoverOverlayBottomLayout(showHistoryProgressBar: Bool) -> VideoCardCoverOverlayBottomLayout {
        let progressReserve = historyProgressBarHeightDp + historyProgressBarClearanceDp
        return VideoCardCoverOverlayBottomLayout(historyProgressBarHeightDp: historyProgressBarHeightDp, compactStatsBottomPaddingDp: compactStatsBaseBottomPaddingDp + progressReserve, floatingDurationBottomPaddingDp: floatingDurationBaseBottomPaddingDp + progressReserve)
    }
}