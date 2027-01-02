import Foundation

/// 上游 video/screen/VideoDetailDomainEffects.kt 的 Swift 对照：详情跨域接线（仅可见时消费主体快照与收藏事件；稍后再看来源 bvid 携带；互动/补充种子转换）。
struct VideoDetailDomainEffectsSpec: Equatable {
    var isVisible: Bool
    var watchLaterSourceBvid: String?
    var consumesSubjectSnapshot: Bool
    var consumesFavoriteFolderEvent: Bool
    var consumesEngagementEvent: Bool
    var showsBulletin: Bool
}

func resolveVideoDetailDomainEffectsSpec(isVisible: Bool, watchLaterSourceBvid: String?, hasSubjectSnapshot: Bool, hasFavoriteFolderEvent: Bool, hasEngagementEvent: Bool) -> VideoDetailDomainEffectsSpec {
    let source = watchLaterSourceBvid?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return VideoDetailDomainEffectsSpec(isVisible: isVisible, watchLaterSourceBvid: source.isEmpty ? nil : source, consumesSubjectSnapshot: isVisible && hasSubjectSnapshot, consumesFavoriteFolderEvent: isVisible && hasFavoriteFolderEvent, consumesEngagementEvent: isVisible && hasEngagementEvent, showsBulletin: isVisible)
}

func shouldConsumeVideoDetailDomainEvents(isVisible: Bool) -> Bool { isVisible }