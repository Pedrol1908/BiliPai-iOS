import Foundation

/// 上游 HomeFeedCardDensityPolicy.kt 的 Swift 对照：首页卡片信息密度。
struct HomeFeedCardDensityPolicy: Equatable {
    let compactMetadata: Bool
    let titleMinLines: Int
    let titleMaxLines: Int
    let compactStatsOnCover: Bool
}

enum HomeFeedCardStyleKind: Equatable { case official, other }
enum HomeWindowWidthSizeClass: Int, Comparable {
    case compact = 0, regular = 1, expanded = 2
    static func < (lhs: HomeWindowWidthSizeClass, rhs: HomeWindowWidthSizeClass) -> Bool { lhs.rawValue < rhs.rawValue }
}

enum HomeFeedCardDensityPolicyResolver {
    static func resolve(style: HomeFeedCardStyleKind, gridColumns: Int, widthSizeClass: HomeWindowWidthSizeClass) -> HomeFeedCardDensityPolicy {
        let denseLargeGrid = widthSizeClass >= .expanded && gridColumns >= 6
        let styleUsesCompactMetadata = style == .official
        return HomeFeedCardDensityPolicy(compactMetadata: styleUsesCompactMetadata || denseLargeGrid, titleMinLines: denseLargeGrid ? 1 : 2, titleMaxLines: 2, compactStatsOnCover: denseLargeGrid)
    }
}