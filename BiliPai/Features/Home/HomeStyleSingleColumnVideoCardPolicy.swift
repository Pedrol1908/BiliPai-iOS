import Foundation

/// 上游 home/components/cards/HomeStyleSingleColumnVideoCard.kt 的 Swift 对照：单列视频卡（转场默认链、紧凑分区卡片轮廓/封面圆角回退与发布时替换 UP 名条件）。
struct SingleColumnCardShapeSpec: Equatable {
    let cardCornerDp: Float
    let coverCornerDp: Float
    let isRectangular: Bool
}

struct SingleColumnCardTransitionDefaultsSpec: Equatable {
    let sharedTransitionEnabled: Bool
    let sourceCaptureEnabled: Bool
}

struct SingleColumnCardParameterDefaultsSpec: Equatable {
    var isFollowing = false
    var showUpBadge = true
    var showPublishTime = false
    var replaceOwnerWithPublishTime = false
    var useLowQualityCover = false
    var transparentCardBackground = false
    var compactPartition = false
    var cardCornerRadiusDp: Float? = nil
}

func resolveSingleColumnCardShapeSpec(compactPartition: Bool, cardCornerRadiusDp: Float?, cardLevelCornerDp: Float = 16, mediaCoverCornerDp: Float = 8) -> SingleColumnCardShapeSpec {
    let cardCorner: Float = compactPartition ? (cardCornerRadiusDp ?? cardLevelCornerDp) : 0
    let coverCorner: Float = cardCornerRadiusDp ?? (compactPartition ? cardLevelCornerDp : mediaCoverCornerDp)
    return SingleColumnCardShapeSpec(cardCornerDp: cardCorner, coverCornerDp: coverCorner, isRectangular: !compactPartition)
}

func resolveSingleColumnCardTransitionDefaultsSpec(transitionEnabled: Bool, sharedTransitionEnabled: Bool?, sourceCaptureEnabled: Bool?) -> SingleColumnCardTransitionDefaultsSpec {
    let shared = sharedTransitionEnabled ?? transitionEnabled
    let capture = sourceCaptureEnabled ?? shared
    return SingleColumnCardTransitionDefaultsSpec(sharedTransitionEnabled: shared, sourceCaptureEnabled: capture)
}

func shouldShowSingleColumnCardPublishTimeSpec(showPublishTime: Bool, replaceOwnerWithPublishTime: Bool) -> Bool {
    showPublishTime || replaceOwnerWithPublishTime
}

func shouldRequestSingleColumnLowQualityCoverSpec(useLowQualityCover: Bool, coverAspectRatioPositive: Bool) -> Bool {
    useLowQualityCover && coverAspectRatioPositive
}