import Foundation

/// 上游 video/ui/components/ChapterListPanel.kt 的 Swift 对照：视频章节面板（章节条位置顶部/底部、展开/收起、当前章节高亮、点击跳转与触感反馈）。
struct ChapterListEntry: Equatable {
    var startSeconds: Double
    var title: String
}

struct ChapterListPanelSpec: Equatable {
    var chapters: [ChapterListEntry]
    var currentIndex: Int
    var isExpanded: Bool
    var barPosition: String
    var showsSwitch: Bool = true
    var usesHapticsOnSeek: Bool = true
}

func resolveChapterListCurrentIndex(chapters: [ChapterListEntry], positionSeconds: Double) -> Int {
    var index = -1
    for (i, chapter) in chapters.enumerated() where positionSeconds >= chapter.startSeconds { index = i }
    return max(index, 0)
}

func resolveChapterListPanelSpec(chapters: [ChapterListEntry], positionSeconds: Double, isExpanded: Bool, barPosition: String) -> ChapterListPanelSpec {
    ChapterListPanelSpec(chapters: chapters, currentIndex: resolveChapterListCurrentIndex(chapters: chapters, positionSeconds: positionSeconds), isExpanded: isExpanded, barPosition: barPosition == "TOP" ? "TOP" : "BOTTOM")
}

func resolveChapterSeekTargetSeconds(_ chapter: ChapterListEntry) -> Double { max(chapter.startSeconds, 0) }