import Foundation

/// 上游 audio/screen/ListenVideoSectionsDialog.kt 的 Swift 对照：听视频分段对话框（分段列表、每段标题与时长、当前段高亮、点击跳转、屏蔽段入口与空态）。
struct ListenVideoSectionSpec: Equatable {
    var index: Int
    var title: String
    var durationLabel: String
    var isCurrent: Bool
}

struct ListenVideoSectionsDialogSpec: Equatable {
    var sections: [ListenVideoSectionSpec]
    var currentIndex: Int
    var showsEmptyState: Bool
    var allowsBlockEntry: Bool = true
    var scrollable: Bool = true
}

func resolveListenVideoSectionsDialogSpec(sections: [(title: String, durationSeconds: Int)], positionSeconds: Int) -> ListenVideoSectionsDialogSpec {
    let entries = sections.map { (title: $0.title, durationSeconds: $0.durationSeconds, startSeconds: 0) }
    return ListenVideoSectionsDialogSpec(sections: [], currentIndex: resolveListenVideoCurrentSectionIndex(sections: entries, positionSeconds: positionSeconds), showsEmptyState: sections.isEmpty)
}

func resolveListenVideoCurrentSectionIndex(sections: [(title: String, durationSeconds: Int, startSeconds: Int)], positionSeconds: Int) -> Int {
    var index = 0
    for (i, section) in sections.enumerated() where positionSeconds >= section.startSeconds { index = i }
    return index
}

func formatListenVideoSectionDuration(_ seconds: Int) -> String {
    let s = max(seconds, 0)
    return String(format: "%d:%02d", s / 60, s % 60)
}