import Foundation

/// 上游 video/ui/section/VideoPlayerSectionContracts.kt 的 Swift 对照：详情播放器分区契约（关联视频/分段/合集/高能看点/CDN 诊断/字幕显示模式等输入集合与就绪判定）。
struct VideoPlayerSectionContractsSpec: Equatable {
    var relatedVideoCount: Int
    var sponsorSegmentCount: Int
    var hasUgcSeason: Bool
    var viewPointCount: Int
    var subtitleDisplayMode: String
    var showsCdnDiagnostics: Bool
    var isReady: Bool
}

func resolveVideoPlayerSectionContractsSpec(hasView: Bool, relatedCount: Int, sponsorCount: Int, hasSeason: Bool, viewPointCount: Int, subtitleMode: String, cdnDiagnosticsEnabled: Bool) -> VideoPlayerSectionContractsSpec {
    VideoPlayerSectionContractsSpec(relatedVideoCount: max(relatedCount, 0), sponsorSegmentCount: max(sponsorCount, 0), hasUgcSeason: hasSeason, viewPointCount: max(viewPointCount, 0), subtitleDisplayMode: subtitleMode, showsCdnDiagnostics: cdnDiagnosticsEnabled, isReady: hasView)
}

func shouldShowSponsorSkipEntry(segmentCount: Int, enabled: Bool) -> Bool { enabled && segmentCount > 0 }