import Foundation

/// 上游 HomeFeedCardStylePolicy.kt 的 Swift 对照：首页卡片样式、封面比例、横排单列与布局参数。
struct HomeFeedCardLayout: Equatable {
    let coverAspectRatio: Float
    let outerPaddingDp: Int
    let itemSpacingDp: Int
    let verticalItemSpacingDp: Int
    let storyCardHorizontalPaddingDp: Int
    let density: HomeFeedCardDensityPolicy
    let cardCornerOverrideDp: Int?
    var compactMetadata: Bool { density.compactMetadata }
    var titleMinLines: Int { density.titleMinLines }
    var titleMaxLines: Int { density.titleMaxLines }
    var compactStatsOnCover: Bool { density.compactStatsOnCover }
}

enum HomeFeedCardStyle: Equatable {
    case current, official, bilipai
}

enum SingleColumnCardStyle: Equatable {
    case horizontal, other
}

enum HomeFeedCoverContentMode: Equatable {
    case fit, crop
}

let HOME_FEED_OFFICIAL_COVER_ASPECT_RATIO: Float = 4.0 / 3.0
let HOME_FEED_BILIPAI_COVER_ASPECT_RATIO: Float = 16.0 / 10.0
let HOME_FEED_FULL_COVER_ASPECT_RATIO: Float = 16.0 / 9.0
let HOME_FEED_CURRENT_COVER_ASPECT_RATIO = HOME_FEED_FULL_COVER_ASPECT_RATIO
let HOME_FEED_OFFICIAL_CARD_CORNER_DP = 8

enum HomeFeedCardStylePolicy {
    static func resolveHomeFeedCoverContentScale(coverAspectRatio: Float) -> HomeFeedCoverContentMode {
        coverAspectRatio == HOME_FEED_FULL_COVER_ASPECT_RATIO ? .fit : .crop
    }

    static func resolveHomeFeedCoverAspectRatio(style: HomeFeedCardStyle, gridColumns: Int = 2, widthSizeClass: WindowWidthSizeClass = .compact) -> Float {
        switch style {
        case .current: return HOME_FEED_FULL_COVER_ASPECT_RATIO
        case .official: return HOME_FEED_OFFICIAL_COVER_ASPECT_RATIO
        case .bilipai: return HOME_FEED_BILIPAI_COVER_ASPECT_RATIO
        }
    }

    static func useHorizontalSingleColumnCard(columns: Int, style: SingleColumnCardStyle) -> Bool {
        columns == 1 && style == .horizontal
    }

    private static func mapWidthClass(_ widthSizeClass: WindowWidthSizeClass) -> HomeWindowWidthSizeClass {
        switch widthSizeClass {
        case .compact: return .compact
        case .medium: return .regular
        case .expanded, .large, .extraLarge: return .expanded
        }
    }

    static func resolveHomeFeedCardLayout(style: HomeFeedCardStyle, gridColumns: Int = 2, widthSizeClass: WindowWidthSizeClass = .compact, nativeMiuix: Bool = false) -> HomeFeedCardLayout {
        let coverAspectRatio = resolveHomeFeedCoverAspectRatio(style: style, gridColumns: gridColumns, widthSizeClass: widthSizeClass)
        let styleKind: HomeFeedCardStyleKind = style == .official ? .official : .other
        let density = HomeFeedCardDensityPolicyResolver.resolve(style: styleKind, gridColumns: gridColumns, widthSizeClass: mapWidthClass(widthSizeClass))
        let gridSpacingDp = nativeMiuix ? 8 : 6
        let storyPadding: Int
        switch style { case .current: storyPadding = 16; case .official: storyPadding = 0; case .bilipai: storyPadding = 8 }
        return HomeFeedCardLayout(coverAspectRatio: coverAspectRatio, outerPaddingDp: gridSpacingDp, itemSpacingDp: gridSpacingDp, verticalItemSpacingDp: gridSpacingDp, storyCardHorizontalPaddingDp: storyPadding, density: density, cardCornerOverrideDp: style == .official ? HOME_FEED_OFFICIAL_CARD_CORNER_DP : nil)
    }
}