import Foundation

/// 上游 video/ui/pager/PortraitVideoLoadPolicy.kt 的 Swift 对照：竖屏播放目标画质、画质标签/菜单、页面播放身份、owner 解析与详情信息合并。
let PORTRAIT_PLAYBACK_TARGET_QUALITY = 64
let PORTRAIT_SWIPE_PREFETCH_OFFSET_THRESHOLD: Float = 0.25
let PORTRAIT_VIDEO_HEAD_PREFETCH_BYTES: Int64 = 1536 * 1024
let PORTRAIT_AUDIO_HEAD_PREFETCH_BYTES: Int64 = 256 * 1024

struct PortraitPagePlaybackIdentity: Equatable {
    var bvid: String
    var aid: Int64
    var cid: Int64
}

struct PortraitPlaybackStreamUrls: Equatable {
    var videoUrl: String
    var audioUrl: String? = nil
    var videoQualityId: Int? = nil
}

func resolvePortraitPlaybackTargetQuality(preferredQuality: Int? = nil) -> Int {
    guard let quality = preferredQuality, quality > 0 else { return PORTRAIT_PLAYBACK_TARGET_QUALITY }
    return quality
}

/// 竖屏 chrome 的短画质标签：自动档（≥127）保持通用“自动”，因为实际轨道逐视频不同。
func resolvePortraitQualityLabel(_ qualityId: Int) -> String {
    switch qualityId {
    case 129: return "HDR Vivid"
    case 100: return "智能修复"
    case 127...: return "自动"
    case 126...: return "杜比"
    case 125...: return "HDR"
    case 120...: return "4K"
    case 116...: return "1080P60"
    case 112...: return "1080P+"
    case 80...: return "1080P"
    case 74...: return "720P60"
    case 64...: return "720P"
    case 32...: return "480P"
    case 16...: return "360P"
    default: return "高清"
    }
}

func resolvePortraitAvailableQualityIds(acceptQualities: [Int], dashVideoIds: [Int]) -> [Int] {
    Array(Set((dashVideoIds + acceptQualities).filter { $0 > 0 })).sorted(by: >)
}

func resolvePortraitQualityMenuLabels(qualityIds: [Int]) -> [String] {
    qualityIds.map { resolvePortraitQualityLabel($0) }
}

/// 专用 playurl 预热期间仍保持画质菜单可用；若两路来源都没有则补上通用低档位。
func resolvePortraitQualityMenuIds(portraitQualityIds: [Int], detailQualityIds: [Int], selectedQualityId: Int) -> [Int] {
    let merged = Array(Set((portraitQualityIds + detailQualityIds + [selectedQualityId]).filter { $0 > 0 })).sorted(by: >)
    if merged.count > 1 { return merged }
    let fallbackLower = [80, 64, 32, 16].filter { $0 < selectedQualityId }
    return Array(Set(merged + fallbackLower)).sorted(by: >)
}

func resolvePortraitDisplayedQualityId(requestedQuality: Int, returnedQuality: Int, dashVideoIds: [Int]) -> Int {
    let available = dashVideoIds.filter { $0 > 0 }
    if requestedQuality >= 127 { return available.max() ?? returnedQuality }
    if let below = available.filter({ $0 <= requestedQuality }).max() { return below }
    if let lowest = available.min() { return lowest }
    if returnedQuality > 0 { return returnedQuality }
    return PORTRAIT_PLAYBACK_TARGET_QUALITY
}

func shouldUsePortraitParallelPlaybackBootstrap(bvid: String, requestedCid: Int64) -> Bool {
    bvid.trimmingCharacters(in: .whitespacesAndNewlines).lowercased().hasPrefix("bv") && requestedCid > 0
}

struct PortraitDetailInfo: Equatable {
    var aid: Int64 = 0
    var bvid: String = ""
    var cid: Int64 = 0
    var title: String = ""
    var pic: String = ""
    var ownerMid: Int64 = 0
    var ownerName: String = ""
    var duration: Int64 = 0
    var viewCount: Int64 = 0
    var likeCount: Int64 = 0
    var firstPageDuration: Int64 = 0
    var hasSeason: Bool = false
}

func resolvePortraitPagePlaybackIdentity(bvid: String, aid: Int64 = 0, cid: Int64 = 0) -> PortraitPagePlaybackIdentity? {
    let normalized = bvid.trimmingCharacters(in: .whitespacesAndNewlines)
    if normalized.isEmpty { return nil }
    return PortraitPagePlaybackIdentity(bvid: normalized, aid: aid, cid: cid)
}

func resolvePortraitPageOwnerMid(_ item: PortraitDetailInfo?) -> Int64 {
    guard let mid = item?.ownerMid, mid > 0 else { return 0 }
    return mid
}

/// 播放启动后把已加载详情的 owner/title/封面/统计合并进仅有 bvid 的页面项。
func enrichPortraitPageItemWithLoadedInfo(existing: PortraitDetailInfo, loaded: PortraitDetailInfo) -> PortraitDetailInfo {
    var result = existing
    if loaded.aid > 0 { result.aid = loaded.aid }
    if loaded.cid > 0 { result.cid = loaded.cid }
    if result.title.isEmpty { result.title = loaded.title }
    if result.pic.isEmpty { result.pic = loaded.pic }
    if loaded.ownerName.isEmpty == false || loaded.ownerMid > 0 { result.ownerName = loaded.ownerName; result.ownerMid = loaded.ownerMid }
    if loaded.viewCount > 0 || loaded.likeCount > 0 { result.viewCount = loaded.viewCount; result.likeCount = loaded.likeCount }
    if result.firstPageDuration <= 0 && loaded.firstPageDuration > 0 { result.firstPageDuration = loaded.firstPageDuration }
    if !result.hasSeason && loaded.hasSeason { result.hasSeason = true }
    return result
}

/// 合集页以轻量项存储，刷新加载的 ViewInfo 需保持独立真相源，避免切集后丢失 ugc_season。
func resolvePortraitDetailInfo(targetBvid: String, sharedInfo: PortraitDetailInfo?, loadedPageInfo: PortraitDetailInfo?, fallbackInfo: PortraitDetailInfo?) -> PortraitDetailInfo? {
    let matchingShared = sharedInfo?.bvid == targetBvid ? sharedInfo : nil
    let matchingLoaded = loadedPageInfo?.bvid == targetBvid ? loadedPageInfo : nil
    let matchingFallback = fallbackInfo?.bvid == targetBvid ? fallbackInfo : nil
    guard var primary = matchingShared ?? matchingLoaded ?? matchingFallback ?? fallbackInfo else { return nil }
    if !primary.hasSeason, let loaded = matchingLoaded, loaded.hasSeason { primary.hasSeason = true }
    return primary
}