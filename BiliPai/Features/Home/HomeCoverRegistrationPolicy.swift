import Foundation

/// 上游 home/components/cards/HomeCoverRegistration.kt 的 Swift 对照：可见卡片封面登记与点击冻结图源继承（仅实际点击卡片的来源实例可继承）。
struct HomeCoverPreloadEntry: Equatable {
    var bvid: String
    var url: String
    var cacheKey: String
    var widthPx: Int
    var heightPx: Int
}

struct HomeCoverRegistrationRequestSpec: Equatable {
    var widthPx: Int = 0
    var heightPx: Int = 0
}

func resolveRegisteredCoverEntry(allowed: Bool, bvid: String, url: String, cacheKey: String, spec: HomeCoverRegistrationRequestSpec?, measuredWidthPx: Int, measuredHeightPx: Int) -> HomeCoverPreloadEntry? {
    if !allowed { return nil }
    let width = spec?.widthPx ?? measuredWidthPx
    let height = spec?.heightPx ?? measuredHeightPx
    if width <= 0 || height <= 0 { return nil }
    return HomeCoverPreloadEntry(bvid: bvid.trimmingCharacters(in: .whitespacesAndNewlines), url: url, cacheKey: cacheKey, widthPx: width, heightPx: height)
}

struct PinnedHomeVideoCardCover: Equatable {
    var url: String
    var cacheKey: String
    var widthPx: Int? = nil
    var heightPx: Int? = nil
}

/// 父详情恢复后不能使用子详情最后一次点击的快照：必须来源实例匹配、仍为活跃像素所有者且为共享返回目标。
func resolvePinnedHomeVideoCardCover(isSharedReturnTarget: Bool, sourceInstanceId: Int64, lastClickedSourceInstanceId: Int64?, isActivePixelOwner: Bool, url: String, cacheKey: String, spec: HomeCoverRegistrationRequestSpec?) -> PinnedHomeVideoCardCover? {
    if !isSharedReturnTarget { return nil }
    if lastClickedSourceInstanceId != sourceInstanceId || !isActivePixelOwner { return nil }
    return PinnedHomeVideoCardCover(url: url, cacheKey: cacheKey, widthPx: spec?.widthPx, heightPx: spec?.heightPx)
}